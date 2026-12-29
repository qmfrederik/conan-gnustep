/*
 * Demonstrates the WinUXTheme UI fixes carried as patches by the gnustep-gui and
 * gnustep-winuxtheme recipes.  Every control is set up the way a Cocoa XIB would
 * leave it, since that is what triggers the bugs.
 *
 * It also builds against Cocoa on macOS, to provide the reference rendering.
 *
 * Options:
 *   -GSTheme <name>       Use another theme (e.g. GNUstep); defaults to WinUXTheme on
 *                         Windows. Not available on macOS.
 *   -measure <case>       Print how tables behave and exit; <case> is all,
 *                         fixed/<name> or autoresize/<name> (see measure.m)
 *   -screenshot <file>    Render the window to a PNG file and exit
 */
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "measure.h"

#ifndef __APPLE__
#import <GNUstepGUI/GSTheme.h>
#endif

/* Makes all columns share the width of the table. */
static void
ResizeAllColumnsToFit(NSTableView *tableView)
{
#ifdef __APPLE__
  [tableView setColumnAutoresizingStyle:
    NSTableViewUniformColumnAutoresizingStyle];
#else
  [tableView setAutoresizesAllColumnsToFit: YES];
#endif
}

#ifdef __APPLE__
/* Caching the display of a view doesn't include the window background, so draw
 * it as part of the content view, or it is transparent in screenshots. */
@interface BackgroundView : NSView
@end

@implementation BackgroundView
- (void) drawRect: (NSRect)rect
{
  [[NSColor windowBackgroundColor] set];
  NSRectFill(rect);
}
@end
#endif

/* Draws a dashed rectangle showing the frame of a sibling control. */
@interface FrameOutlineView : NSView
@end

@implementation FrameOutlineView
- (void) drawRect: (NSRect)rect
{
  NSBezierPath *path = [NSBezierPath bezierPathWithRect:
    NSInsetRect([self bounds], 0.5, 0.5)];
  CGFloat dash[2] = { 3, 2 };

  [path setLineDash: dash count: 2 phase: 0];
  [[NSColor redColor] set];
  [path stroke];
}
@end

@interface DemoController : NSObject
{
  NSWindow *window;
  NSTableView *table;
  NSMutableArray *removedColumns;
  NSArray *rows;
  NSString *screenshotPath;
  NSSearchField *editedSearchField;
}
- (id) initWithScreenshotPath: (NSString *)path;
@end

@implementation DemoController

- (id) initWithScreenshotPath: (NSString *)path
{
  if ((self = [super init]) != nil)
    {
      screenshotPath = [path copy];
      removedColumns = [NSMutableArray new];
      rows = [[NSArray alloc] initWithObjects:
        [NSArray arrayWithObjects: @"OK", @"Apple", @"Fruit", @"12", @"In stock", nil],
        [NSArray arrayWithObjects: @"OK", @"Banana", @"Fruit", @"30", @"In stock", nil],
        [NSArray arrayWithObjects: @"--", @"Carrot", @"Vegetable", @"0", @"Out of stock", nil],
        [NSArray arrayWithObjects: @"--", @"Leek", @"Vegetable", @"0", @"Out of stock", nil],
        [NSArray arrayWithObjects: @"OK", @"Cherry", @"Fruit", @"150", @"In stock", nil],
        nil];
    }
  return self;
}

- (void) dealloc
{
  [window release];
  [removedColumns release];
  [rows release];
  [screenshotPath release];
  [super dealloc];
}

- (NSTextField *) labelWithFrame: (NSRect)frame
                            text: (NSString *)text
                            bold: (BOOL)bold
{
  NSTextField *label = [[NSTextField alloc] initWithFrame: frame];

  [label setStringValue: text];
  [label setEditable: NO];
  [label setSelectable: NO];
  [label setBezeled: NO];
  [label setDrawsBackground: NO];
  if (bold)
    {
      [label setFont: [NSFont boldSystemFontOfSize: 0]];
    }
  return [label autorelease];
}

- (void) addLabel: (NSString *)text
            frame: (NSRect)frame
             bold: (BOOL)bold
       resizeMask: (NSUInteger)mask
{
  NSTextField *label = [self labelWithFrame: frame text: text bold: bold];

  [label setAutoresizingMask: mask];
  [[window contentView] addSubview: label];
}

/* A rounded push button with the frame Interface Builder gives it (32 pt
 * high), with the frame outlined so the bezel inset is visible. */
- (void) addRoundedButton: (NSString *)title frame: (NSRect)frame
{
  FrameOutlineView *outline = [[FrameOutlineView alloc] initWithFrame: frame];
  NSButton *button = [[NSButton alloc] initWithFrame: frame];

  [outline setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: outline];
  [outline release];

  [button setTitle: title];
  [button setButtonType: NSMomentaryPushInButton];
  [button setBezelStyle: NSRoundedBezelStyle];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];
}

- (NSTableColumn *) columnWithIdentifier: (NSString *)identifier
                                   title: (NSString *)title
                                   width: (CGFloat)width
{
  NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier: identifier];

  [[column headerCell] setStringValue: title];
  [column setWidth: width];
  [column setMinWidth: 30];
  [column setEditable: NO];
  return [column autorelease];
}

- (void) buildTableSection
{
  NSScrollView *scrollView;
  NSArray *extraColumns;
  NSUInteger i;

  [self addLabel: @"Table: columns fill the table (gnustep-gui 0005), "
                  @"selection uses the Windows highlight (WinUXTheme 0001)"
           frame: NSMakeRect(20, 600, 720, 18)
            bold: YES
      resizeMask: NSViewWidthSizable | NSViewMinYMargin];

  scrollView = [[NSScrollView alloc] initWithFrame: NSMakeRect(20, 360, 720, 235)];
  [scrollView setHasVerticalScroller: YES];
  [scrollView setHasHorizontalScroller: YES];
  [scrollView setBorderType: NSBezelBorder];
  [scrollView setAutoresizingMask: NSViewWidthSizable | NSViewHeightSizable];

  table = [[NSTableView alloc] initWithFrame: [[scrollView contentView] bounds]];
  [table addTableColumn: [self columnWithIdentifier: @"0" title: @"Status" width: 50]];
  [table addTableColumn: [self columnWithIdentifier: @"1" title: @"Name" width: 100]];
  [table addTableColumn: [self columnWithIdentifier: @"2" title: @"Category" width: 100]];
  [table addTableColumn: [self columnWithIdentifier: @"3" title: @"Qty" width: 40]];
  [table addTableColumn: [self columnWithIdentifier: @"4" title: @"Availability" width: 345]];
  extraColumns = [NSArray arrayWithObjects:
    [self columnWithIdentifier: @"5" title: @"Origin" width: 100],
    [self columnWithIdentifier: @"6" title: @"Season" width: 100],
    [self columnWithIdentifier: @"7" title: @"Color" width: 100],
    nil];
  for (i = 0; i < [extraColumns count]; i++)
    {
      [table addTableColumn: [extraColumns objectAtIndex: i]];
    }
  [table setUsesAlternatingRowBackgroundColors: YES];
  [table setAllowsMultipleSelection: NO];
  [table setDataSource: (id)self];
  ResizeAllColumnsToFit(table);

  [scrollView setDocumentView: table];
  [[window contentView] addSubview: scrollView];
  [scrollView release];

  /* Like an application hiding optional columns after loading its nib: the
   * remaining columns are narrower than the table, which must refit them. */
  for (i = 0; i < [extraColumns count]; i++)
    {
      NSTableColumn *column = [extraColumns objectAtIndex: i];

      [removedColumns addObject: column];
      [table removeTableColumn: column];
    }

  [table reloadData];
  [table selectRowIndexes: [NSIndexSet indexSetWithIndex: 1]
     byExtendingSelection: NO];
}

- (void) addColumn: (id)sender
{
  NSTableColumn *column = [removedColumns lastObject];

  if (column != nil)
    {
      [column retain];
      [removedColumns removeLastObject];
      [table addTableColumn: column];
      [column release];
    }
}

- (void) removeColumn: (id)sender
{
  NSArray *columns = [table tableColumns];

  if ([columns count] > 1)
    {
      NSTableColumn *column = [columns lastObject];

      [removedColumns addObject: column];
      [table removeTableColumn: column];
    }
}

- (void) buildColumnButtons
{
  NSButton *button;

  button = [[NSButton alloc] initWithFrame: NSMakeRect(20, 322, 130, 32)];
  [button setTitle: @"Remove Column"];
  [button setBezelStyle: NSRoundedBezelStyle];
  [button setTarget: self];
  [button setAction: @selector(removeColumn:)];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];

  button = [[NSButton alloc] initWithFrame: NSMakeRect(150, 322, 130, 32)];
  [button setTitle: @"Add Column"];
  [button setBezelStyle: NSRoundedBezelStyle];
  [button setTarget: self];
  [button setAction: @selector(addColumn:)];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];

  [self addLabel: @"Expected: no empty area right of the last column, also after resizing the window."
           frame: NSMakeRect(290, 328, 450, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];
}

- (void) buildButtonSection
{
  [self addLabel: @"Rounded push buttons (WinUXTheme 0002)"
           frame: NSMakeRect(20, 288, 350, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: bezel inset ~10x7 px inside the dashed 32 pt XIB frame."
           frame: NSMakeRect(20, 270, 370, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  /* Frames of the Cancel and OK buttons of a typical Cocoa XIB */
  [self addRoundedButton: @"Cancel" frame: NSMakeRect(20, 232, 130, 32)];
  [self addRoundedButton: @"OK" frame: NSMakeRect(160, 232, 82, 32)];
}

- (void) buildSearchFieldSection
{
  NSSearchField *searchField;

  [self addLabel: @"Search field (gnustep-gui 0006)"
           frame: NSMakeRect(400, 288, 340, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: white interior, also while typing."
           frame: NSMakeRect(400, 270, 340, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  searchField = [[NSSearchField alloc] initWithFrame: NSMakeRect(400, 238, 340, 22)];
  /* Interface Builder doesn't write drawsBackground for search fields, so
   * GNUstep decodes them with drawsBackground == NO. */
  [searchField setDrawsBackground: NO];
  [[searchField cell] setPlaceholderString: @"Search"];
  [searchField setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: searchField];
  [searchField release];
}

/* Search fields next to plain text fields, which are the reference for how a
 * text box looks in each state. */
- (void) buildFieldStateSection
{
  NSArray *states = [NSArray arrayWithObjects: @"Bezeled, enabled",
    @"Bezeled, disabled", @"Borderless, enabled", @"Borderless, disabled", nil];
  NSUInteger i;

  [self addLabel: @"Field states (gnustep-gui 0006)"
           frame: NSMakeRect(1190, 720, 370, 18)
            bold: YES
      resizeMask: NSViewMinYMargin];
  [self addLabel: @"Search field (left) and text field (right)."
           frame: NSMakeRect(1190, 700, 370, 18)
            bold: NO
      resizeMask: NSViewMinYMargin];

  for (i = 0; i < [states count]; i++)
    {
      CGFloat y = 640 - i * 56;
      BOOL bezeled = i < 2;
      BOOL enabled = i % 2 == 0;
      NSSearchField *searchField = [[NSSearchField alloc]
        initWithFrame: NSMakeRect(1190, y, 180, 22)];
      NSTextField *textField = [[NSTextField alloc]
        initWithFrame: NSMakeRect(1380, y, 180, 22)];
      NSArray *fields = [NSArray arrayWithObjects: searchField, textField, nil];
      NSUInteger f;

      [self addLabel: [states objectAtIndex: i]
               frame: NSMakeRect(1190, y + 24, 370, 18)
                bold: NO
          resizeMask: NSViewMinYMargin];

      for (f = 0; f < [fields count]; f++)
        {
          NSTextField *field = [fields objectAtIndex: f];

          [field setStringValue: @"Apple"];
          [field setBezeled: bezeled];
          /* A bezeled search field from a nib doesn't draw its background */
          [field setDrawsBackground: !(bezeled && field == searchField)];
          [field setEnabled: enabled];
          [field setAutoresizingMask: NSViewMinYMargin];
          [[window contentView] addSubview: field];
        }
      if (i == 0)
        {
          editedSearchField = searchField;
        }
      [searchField release];
      [textField release];
    }
}

- (void) buildPopUpSection
{
  NSPopUpButton *popUp;
  NSMenu *menu;
  NSArray *titles = [NSArray arrayWithObjects: @"Extra small", @"Medium", @"Large", nil];
  NSUInteger i;

  [self addLabel: @"Pop-up buttons (gnustep-gui 0007)"
           frame: NSMakeRect(20, 200, 350, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: both look the same; no check mark, titles aligned."
           frame: NSMakeRect(20, 182, 370, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  /* Items as decoded from a nib keep the default check mark image; once the
   * selection changes in code, the items change state. */
  popUp = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(20, 148, 170, 26)
                                     pullsDown: NO];
  menu = [[NSMenu alloc] initWithTitle: @""];
  for (i = 0; i < [titles count]; i++)
    {
      NSMenuItem *item = [[NSMenuItem alloc] initWithTitle: [titles objectAtIndex: i]
                                                    action: NULL
                                             keyEquivalent: @""];
      [menu addItem: item];
      [item release];
    }
  [popUp setMenu: menu];
  [menu release];
  [popUp selectItemAtIndex: 1];
  [popUp setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: popUp];
  [popUp release];

  /* Reference: items added through the pop-up button have no state image. */
  popUp = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(200, 148, 170, 26)
                                     pullsDown: NO];
  [popUp addItemsWithTitles: titles];
  [popUp selectItemAtIndex: 1];
  [popUp setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: popUp];
  [popUp release];
}

- (void) buildComboBoxSection
{
  NSComboBox *comboBox;

  [self addLabel: @"Combo box (WinUXTheme 0003)"
           frame: NSMakeRect(400, 200, 340, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: a down arrow, not \"...\", on the button."
           frame: NSMakeRect(400, 182, 340, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  comboBox = [[NSComboBox alloc] initWithFrame: NSMakeRect(400, 148, 200, 26)];
  [comboBox addItemsWithObjectValues:
    [NSArray arrayWithObjects: @"Apple", @"Banana", @"Cherry", nil]];
  [comboBox setStringValue: @"Apple"];
  [comboBox setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: comboBox];
  [comboBox release];
}

- (void) buildCircularButtonSection
{
  NSButton *button;
  FrameOutlineView *outline;
  NSRect frame;

  [self addLabel: @"Circular image and help buttons (WinUXTheme 0004)"
           frame: NSMakeRect(20, 116, 720, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: round bezels behind the icon and the \"?\", "
                  @"no rectangular push button."
           frame: NSMakeRect(20, 98, 720, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  /* An NSInfo image button as archived by Interface Builder: type="round"
   * bezelStyle="circular" imagePosition="only" borderStyle="border", 39x38. */
  frame = NSMakeRect(20, 52, 39, 38);
  outline = [[FrameOutlineView alloc] initWithFrame: frame];
  [outline setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: outline];
  [outline release];

  button = [[NSButton alloc] initWithFrame: frame];
  [button setButtonType: NSMomentaryPushInButton];
  [button setBezelStyle: NSCircularBezelStyle];
  [button setBordered: YES];
  [button setImage: [NSImage imageNamed: @"NSInfo"]];
  [button setImagePosition: NSImageOnly];
  [[button cell] setImageScaling: NSImageScaleProportionallyDown];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];

  /* A circular button with a single character, and a help button */
  button = [[NSButton alloc] initWithFrame: NSMakeRect(70, 54, 34, 34)];
  [button setButtonType: NSMomentaryPushInButton];
  [button setBezelStyle: NSCircularBezelStyle];
  [button setTitle: @"+"];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];

  button = [[NSButton alloc] initWithFrame: NSMakeRect(115, 58, 25, 25)];
  [button setButtonType: NSMomentaryPushInButton];
  [button setBezelStyle: NSHelpButtonBezelStyle];
  [button setTitle: @""];
  [button setAutoresizingMask: NSViewMaxYMargin];
  [[window contentView] addSubview: button];
  [button release];
}

- (void) shiftSubviewsUp: (CGFloat)delta
{
  NSEnumerator *e = [[[window contentView] subviews] objectEnumerator];
  NSView *view;

  while ((view = [e nextObject]) != nil)
    {
      NSRect frame = [view frame];

      frame.origin.y += delta;
      [view setFrame: frame];
    }
}

- (void) buildEmptyTableSection
{
  NSScrollView *scrollView;
  NSTableView *emptyTable;

  [self addLabel: @"Table without rows (gnustep-gui 0008)"
           frame: NSMakeRect(20, 134, 720, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: alternating stripes fill the empty table, as in Cocoa."
           frame: NSMakeRect(20, 116, 720, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  /* A table which has no rows yet, like a log before anything is recorded */
  scrollView = [[NSScrollView alloc] initWithFrame: NSMakeRect(20, 40, 720, 72)];
  [scrollView setHasVerticalScroller: YES];
  [scrollView setBorderType: NSBezelBorder];
  [scrollView setAutoresizingMask: NSViewMaxYMargin];

  emptyTable = [[NSTableView alloc] initWithFrame: [[scrollView contentView] bounds]];
  [emptyTable addTableColumn: [self columnWithIdentifier: @"0" title: @"Item" width: 60]];
  [emptyTable addTableColumn: [self columnWithIdentifier: @"1" title: @"Date" width: 80]];
  [emptyTable addTableColumn: [self columnWithIdentifier: @"2" title: @"Description" width: 400]];
  [emptyTable setUsesAlternatingRowBackgroundColors: YES];
  [emptyTable setDataSource: (id)self];
  [scrollView setDocumentView: emptyTable];
  [[window contentView] addSubview: scrollView];
  [emptyTable release];
  [scrollView release];
}

- (void) buildHorizontalScrollerSection
{
  NSInteger i;

  [self addLabel: @"Horizontal scrollers"
           frame: NSMakeRect(780, 720, 380, 18)
            bold: YES
      resizeMask: NSViewMinYMargin];
  [self addLabel: @"Expected: both tables show a horizontal scroller (columns wider than the view)."
           frame: NSMakeRect(780, 700, 380, 18)
            bold: NO
      resizeMask: NSViewMinYMargin];

  /* Scroll views laid out at their XIB size, then narrowed by the window layout;
   * "lastColumnOnly" autoresizing; the first one also has autohidesScrollers. */
  for (i = 0; i < 2; i++)
    {
      NSScrollView *scrollView = [[NSScrollView alloc]
        initWithFrame: NSMakeRect(780, i == 0 ? 480 : 240, 613, 200)];
      NSTableView *wide;
      NSUInteger c;
      CGFloat widths[] = { 156, 67, 40, 40, 56, 70, 28, 52, 56 };

      [scrollView setHasVerticalScroller: YES];
      [scrollView setHasHorizontalScroller: YES];
      [scrollView setAutohidesScrollers: i == 0];
      [scrollView setBorderType: NSBezelBorder];
      [scrollView setAutoresizingMask: NSViewWidthSizable | NSViewMinYMargin];

      wide = [[NSTableView alloc] initWithFrame: [[scrollView contentView] bounds]];
      for (c = 0; c < 9; c++)
        {
          NSTableColumn *column = [self columnWithIdentifier: [NSString stringWithFormat: @"w%ld", (long)c]
                                                       title: [NSString stringWithFormat: @"Col %lu", (unsigned long)c]
                                                       width: i == 0 ? widths[c] : widths[c] * 1.66];
          [column setMinWidth: 10];
          [column setMaxWidth: 1000];
          [wide addTableColumn: column];
        }
      if (i == 0)
        [wide setColumnAutoresizingStyle: NSTableViewLastColumnOnlyAutoresizingStyle];
      [wide setAutosaveTableColumns: NO];
      [wide setDataSource: (id)self];
      [scrollView setDocumentView: wide];
      [[window contentView] addSubview: scrollView];
      if (i == 1)
        [wide sizeToFit];
      /* narrower than in the XIB */
      [scrollView setFrameSize: NSMakeSize(380, 200)];
      [wide release];
      [scrollView release];
      [self addLabel: i == 0 ? @"autohidesScrollers = YES, lastColumnOnly"
                             : @"autohidesScrollers = NO, sizeToFit"
               frame: NSMakeRect(780, i == 0 ? 462 : 222, 380, 18)
                bold: NO
          resizeMask: NSViewMinYMargin];
    }
}

- (void) buildCappedColumnsSection
{
  NSScrollView *scrollView;
  NSTableView *capped;
  NSArray *specs = [NSArray arrayWithObjects:
    [NSArray arrayWithObjects: @"Category", [NSNumber numberWithInt: 70], [NSNumber numberWithInt: 80], nil],
    [NSArray arrayWithObjects: @"Status", [NSNumber numberWithInt: 50], [NSNumber numberWithInt: 70], nil],
    [NSArray arrayWithObjects: @"Info", [NSNumber numberWithInt: 40], [NSNumber numberWithInt: 100], nil],
    nil];
  NSInteger i;

  [self addLabel: @"Table with capped columns"
           frame: NSMakeRect(780, 180, 380, 18)
            bold: YES
      resizeMask: NSViewMinYMargin];
  [self addLabel: @"Expected: stripes and header fill the whole width, no white gap."
           frame: NSMakeRect(780, 162, 380, 18)
            bold: NO
      resizeMask: NSViewMinYMargin];

  /* No rows, alternating colors, header, maxWidth on every column, and
   * all columns autoresizing to fit */
  scrollView = [[NSScrollView alloc] initWithFrame: NSMakeRect(780, 40, 380, 118)];
  [scrollView setHasVerticalScroller: YES];
  [scrollView setAutohidesScrollers: YES];
  [scrollView setBorderType: NSBezelBorder];
  [scrollView setAutoresizingMask: NSViewMinYMargin];

  capped = [[NSTableView alloc] initWithFrame: [[scrollView contentView] bounds]];
  for (i = 0; i < 3; i++)
    {
      NSArray *spec = [specs objectAtIndex: i];
      NSTableColumn *column = [self columnWithIdentifier: [NSString stringWithFormat: @"%ld", (long)i]
                                                   title: [spec objectAtIndex: 0]
                                                   width: [[spec objectAtIndex: 1] doubleValue]];

      [column setMinWidth: [[spec objectAtIndex: 1] doubleValue] - 10];
      [column setMaxWidth: [[spec objectAtIndex: 2] doubleValue]];
      [capped addTableColumn: column];
    }
  [capped setUsesAlternatingRowBackgroundColors: YES];
  ResizeAllColumnsToFit(capped);
  [capped setDataSource: (id)self];
  [scrollView setDocumentView: capped];
  [[window contentView] addSubview: scrollView];
  [capped release];
  [scrollView release];
}

/* An expanded folder with two children, one of them selected */
- (void) buildOutlineSection
{
  NSScrollView *scrollView;
  NSOutlineView *outline;
  NSTableColumn *column;

  [self addLabel: @"Outline view (gnustep-gui 0010)"
           frame: NSMakeRect(490, 236, 260, 18)
            bold: YES
      resizeMask: NSViewMaxYMargin];
  [self addLabel: @"Expected: white text on the selected row."
           frame: NSMakeRect(490, 218, 260, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  scrollView = [[NSScrollView alloc] initWithFrame: NSMakeRect(490, 154, 250, 60)];
  [scrollView setBorderType: NSBezelBorder];
  [scrollView setAutoresizingMask: NSViewMaxYMargin];

  outline = [[NSOutlineView alloc] initWithFrame: [[scrollView contentView] bounds]];
  column = [self columnWithIdentifier: @"name" title: @"Name" width: 246];
  [outline addTableColumn: column];
  [outline setOutlineTableColumn: column];
  [outline setHeaderView: nil];
  [outline setUsesAlternatingRowBackgroundColors: YES];
  [outline setDataSource: (id)self];
  [scrollView setDocumentView: outline];
  [[window contentView] addSubview: scrollView];
  [outline expandItem: @"Fruit"];
  [outline selectRowIndexes: [NSIndexSet indexSetWithIndex: 1]
       byExtendingSelection: NO];
  [outline release];
  [scrollView release];
}

- (NSInteger) outlineView: (NSOutlineView *)outlineView
   numberOfChildrenOfItem: (id)item
{
  if (item == nil)
    {
      return 1;
    }
  return [item isEqual: @"Fruit"] ? 2 : 0;
}

- (id) outlineView: (NSOutlineView *)outlineView
             child: (NSInteger)index
            ofItem: (id)item
{
  if (item == nil)
    {
      return @"Fruit";
    }
  return index == 0 ? @"Apple" : @"Banana";
}

- (BOOL) outlineView: (NSOutlineView *)outlineView isItemExpandable: (id)item
{
  return [item isEqual: @"Fruit"];
}

- (id) outlineView: (NSOutlineView *)outlineView
objectValueForTableColumn: (NSTableColumn *)column
            byItem: (id)item
{
  return item;
}

- (void) applicationDidFinishLaunching: (NSNotification *)notification
{
  NSString *measurement = [[NSUserDefaults standardUserDefaults]
    stringForKey: @"measure"];

  if (measurement != nil)
    {
      /* Like the screenshot, run once the application is running, rather than
       * from within the launch notification. */
      [self performSelector: @selector(measure:)
                 withObject: measurement
                 afterDelay: 0];
      return;
    }

  window = [[NSWindow alloc] initWithContentRect: NSMakeRect(40, 20, 1580, 750)
                                       styleMask: NSTitledWindowMask | NSClosableWindowMask
                                                  | NSMiniaturizableWindowMask | NSResizableWindowMask
                                         backing: NSBackingStoreBuffered
                                           defer: NO];
#ifdef __APPLE__
  [window setTitle: @"WinUXTheme demo (Cocoa)"];
  /* Don't follow the system's dark mode; the other platforms are light. */
  [window setAppearance: [NSAppearance appearanceNamed: NSAppearanceNameAqua]];

  BackgroundView *background = [[BackgroundView alloc]
    initWithFrame: [[window contentView] frame]];
  [window setContentView: background];
  [background release];
#else
  [window setTitle: [NSString stringWithFormat: @"WinUXTheme demo (theme: %@)",
                              [[GSTheme theme] name]]];
#endif
  /* Keep the content at its full size, also on screens which are smaller than
   * the window (as on CI), so screenshots aren't clipped. */
  [window setMinSize: [window frameRectForContentRect:
                                NSMakeRect(0, 0, 1580, 750)].size];
  [window setContentSize: NSMakeSize(1580, 750)];
  [window setReleasedWhenClosed: NO];

  [self buildTableSection];
  [self buildColumnButtons];
  [self buildButtonSection];
  [self buildSearchFieldSection];
  [self buildPopUpSection];
  [self buildComboBoxSection];
  [self buildCircularButtonSection];
  [self shiftSubviewsUp: 120];
  [self buildEmptyTableSection];
  [self buildHorizontalScrollerSection];
  [self buildCappedColumnsSection];
  [self buildOutlineSection];
  [self buildFieldStateSection];
  [self addLabel: @"Run with -GSTheme GNUstep to compare with the default theme."
           frame: NSMakeRect(20, 20, 720, 18)
            bold: NO
      resizeMask: NSViewMaxYMargin];

  [window makeKeyAndOrderFront: nil];
  [window makeFirstResponder: table];

  if (screenshotPath != nil)
    {
      [self performSelector: @selector(saveScreenshot)
                 withObject: nil
                 afterDelay: 0.5];
    }
}

- (void) measure: (NSString *)name
{
  int status = MeasureTables(name);

  fflush(stdout);
  /* Exit directly: -terminate: depends on the window server, and the exit
   * status tells CTest whether the case is known. */
  exit(status);
}

- (void) writeScreenshot: (NSString *)path
{
  NSView *view = [window contentView];
  NSBitmapImageRep *rep = [view bitmapImageRepForCachingDisplayInRect: [view bounds]];
  NSData *png;

  [view cacheDisplayInRect: [view bounds] toBitmapImageRep: rep];
  png = [rep representationUsingType: NSPNGFileType
                          properties: [NSDictionary dictionary]];
  if (png == nil || ![png writeToFile: path atomically: YES])
    {
      NSLog(@"Failed to save a screenshot to %@", path);
      exit(1);
    }
  NSLog(@"Saved a screenshot to %@", path);
}

/* Saves the window as it is, and again while a search field is being edited,
 * which shows the field editor. */
- (void) saveScreenshot
{
  [self writeScreenshot: screenshotPath];
  [window makeFirstResponder: editedSearchField];
  [self writeScreenshot: [[[screenshotPath stringByDeletingPathExtension]
    stringByAppendingString: @"-editing"] stringByAppendingPathExtension: @"png"]];
  [NSApp terminate: nil];
}

- (BOOL) applicationShouldTerminateAfterLastWindowClosed: (NSApplication *)sender
{
  return YES;
}

- (NSInteger) numberOfRowsInTableView: (NSTableView *)tableView
{
  return tableView == table ? [rows count] : 0;
}

- (id) tableView: (NSTableView *)tableView
objectValueForTableColumn: (NSTableColumn *)column
             row: (NSInteger)row
{
  NSArray *values = [rows objectAtIndex: row];
  NSInteger index = [[column identifier] integerValue];

  return index < (NSInteger)[values count] ? [values objectAtIndex: index] : @"-";
}

@end

int main(int argc, const char *argv[])
{
  NSAutoreleasePool *pool = [NSAutoreleasePool new];
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  DemoController *controller;

#ifdef _WIN32
  /* The command line (-GSTheme ...) and user defaults take precedence. */
  [defaults registerDefaults:
    [NSDictionary dictionaryWithObject: @"WinUXTheme" forKey: @"GSTheme"]];
#endif

  controller = [[DemoController alloc] initWithScreenshotPath:
    [defaults stringForKey: @"screenshot"]];

  [NSApplication sharedApplication];
#ifdef __APPLE__
  /* Without an application bundle, the window can't become active otherwise. */
  [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
  [NSApp activateIgnoringOtherApps: YES];
#endif
  [NSApp setDelegate: (id)controller];
  [NSApp run];

  [controller release];
  [pool release];
  return 0;
}
