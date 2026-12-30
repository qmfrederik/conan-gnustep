/*
 * Prints how a table behaves when its columns don't cover the enclosing scroll
 * view.  The output of Cocoa (on macOS) is the reference for GNUstep, so this
 * only uses API which both have.
 */
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#include <stdio.h>

#import "measure.h"

@interface MeasureTarget : NSObject
{
  NSMutableString *events;
}
- (NSString *) takeEvents;
@end

@implementation MeasureTarget

- (id) init
{
  if ((self = [super init]) != nil)
    {
      events = [NSMutableString new];
    }
  return self;
}

- (void) dealloc
{
  [events release];
  [super dealloc];
}

- (void) record: (NSString *)name table: (NSTableView *)table
{
  [events appendFormat: @" %@(clickedColumn=%ld clickedRow=%ld)", name,
    (long)[table clickedColumn], (long)[table clickedRow]];
}

- (void) action: (id)sender
{
  [self record: @"action" table: sender];
}

- (void) doubleAction: (id)sender
{
  [self record: @"doubleAction" table: sender];
}

- (NSString *) takeEvents
{
  NSString *result = [NSString stringWithString: events];

  [events setString: @""];
  return [result length] > 0 ? result : @" none";
}

- (NSInteger) numberOfRowsInTableView: (NSTableView *)tableView
{
  return 3;
}

- (id) tableView: (NSTableView *)tableView
objectValueForTableColumn: (NSTableColumn *)column
             row: (NSInteger)row
{
  return @"x";
}

@end

#ifdef __APPLE__
/* Handles events until the window is key, which activation makes it
 * asynchronously.  Gives up after a few seconds. */
static void
WaitUntilKey(NSWindow *window)
{
  NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow: 5];

  [NSApp activateIgnoringOtherApps: YES];
  while (!([NSApp isActive] && [window isKeyWindow])
         && [deadline timeIntervalSinceNow] > 0)
    {
      NSEvent *event = [NSApp nextEventMatchingMask: NSEventMaskAny
        untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.1]
           inMode: NSDefaultRunLoopMode
          dequeue: YES];

      if (event != nil)
        {
          [NSApp sendEvent: event];
        }
    }
}
#endif

static void
PrintGeometry(const char *step, NSScrollView *scrollView, NSTableView *table)
{
  NSArray *columns = [table tableColumns];
  CGFloat clipWidth = NSWidth([[scrollView contentView] bounds]);
  NSUInteger i;

  [scrollView tile];
  [table tile];

  printf("  %s: clip=%g table=%g header=%g row=%g columns=[", step, clipWidth,
         NSWidth([table frame]), NSWidth([[table headerView] frame]),
         [table numberOfRows] > 0 ? NSWidth([table rectOfRow: 0]) : 0.0);
  for (i = 0; i < [columns count]; i++)
    {
      NSTableColumn *column = [columns objectAtIndex: i];

      printf("%s%g%s", i > 0 ? " " : "", [column width],
             [column isHidden] ? "(hidden)" : "");
    }
  printf("]\n");

  /* Near the right edge of the visible area */
  printf("    columnAtPoint(clip - 5)=%ld",
         (long)[table columnAtPoint: NSMakePoint(clipWidth - 5, 5)]);
  @try
    {
      NSIndexSet *indexes = [table columnIndexesInRect:
        NSMakeRect(0, 0, clipWidth, 10)];

      printf(" columnIndexesInRect(visible width)=%lu",
             (unsigned long)[indexes count]);
      indexes = [table columnIndexesInRect:
        NSMakeRect(clipWidth - 10, 0, 5, 10)];
      printf(" columnIndexesInRect(right edge)=%lu\n",
             (unsigned long)[indexes count]);
    }
  @catch (NSException *exception)
    {
      printf(" columnIndexesInRect raised %s\n", [[exception name] UTF8String]);
    }
}

/* Clicks at a point in table coordinates.  The mouse down goes straight to the
 * table, so that the window can't use it for anything else. */
static void
Click(NSWindow *window, NSTableView *table, NSPoint point,
      NSInteger clickCount)
{
  NSEvent *down;
  NSEvent *up;

  point = [table convertPoint: point toView: nil];
  down = [NSEvent mouseEventWithType: NSLeftMouseDown
                            location: point
                       modifierFlags: 0
                           timestamp: [[NSProcessInfo processInfo] systemUptime]
                        windowNumber: [window windowNumber]
                             context: nil
                         eventNumber: 0
                          clickCount: clickCount
                            pressure: 1.0];
  up = [NSEvent mouseEventWithType: NSLeftMouseUp
                          location: point
                     modifierFlags: 0
                         timestamp: [[NSProcessInfo processInfo] systemUptime]
                      windowNumber: [window windowNumber]
                           context: nil
                       eventNumber: 0
                        clickCount: clickCount
                          pressure: 0.0];

  /* Queue both, as mouseDown waits for the mouse up, then take the mouse down
   * off the queue: GNUstep's mouseDown expects it to be the current event. */
  [NSApp postEvent: down atStart: NO];
  [NSApp postEvent: up atStart: NO];
  down = [NSApp nextEventMatchingMask: NSLeftMouseDownMask
                            untilDate: [NSDate distantPast]
                               inMode: NSDefaultRunLoopMode
                              dequeue: YES];
  if (down == nil)
    {
      printf("  the mouse down wasn't queued\n");
    }
  [table mouseDown: down];
  /* Don't leave the mouse up for the next click if mouseDown didn't take it. */
  while ([NSApp nextEventMatchingMask: NSLeftMouseUpMask
                            untilDate: [NSDate distantPast]
                               inMode: NSDefaultRunLoopMode
                              dequeue: YES] != nil)
    {
    }
}

/* Clicks the third row of the first column.  If this doesn't select the row,
 * clicks don't work and the results of the other ones mean nothing.
 * On Cocoa, the first clicks in a new window can miss all rows even though the
 * window is key, so this retries until the timeout. */
static BOOL
ControlClick(NSWindow *window, NSTableView *table, MeasureTarget *target,
             NSTimeInterval timeout)
{
  NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow: timeout];
  int attempts = 1;
  NSPoint point = NSMakePoint(NSMidX([table rectOfColumn: 0]),
                              NSMidY([table rectOfRow: 2]));
  BOOL selected;

  Click(window, table, point, 1);
  while ([table selectedRow] != 2 && [deadline timeIntervalSinceNow] > 0)
    {
      [target takeEvents];
      [[NSRunLoop currentRunLoop] runUntilDate:
        [NSDate dateWithTimeIntervalSinceNow: 0.1]];
      Click(window, table, point, 1);
      attempts++;
    }
  selected = ([table selectedRow] == 2);
  printf("  control click on the first column:%s selectedRow=%ld attempts=%d%s\n",
         [[target takeEvents] UTF8String], (long)[table selectedRow], attempts,
         selected ? "" : " FAILED: expected 2");
  if (!selected)
    {
      NSView *hit = [[window contentView]
        hitTest: [table convertPoint: point toView: nil]];

      printf("    app active=%d window key=%d window visible=%d hit view=%s\n",
             (int)[NSApp isActive], (int)[window isKeyWindow],
             (int)[window isVisible],
             hit != nil ? [NSStringFromClass([hit class]) UTF8String] : "none");
    }
  [table deselectAll: nil];
  return selected;
}

/* Clicks the second row, 5 pt from the right edge of the visible area. */
static void
ClickRightEdge(NSWindow *window, NSScrollView *scrollView, NSTableView *table,
               MeasureTarget *target, NSInteger clickCount)
{
  NSPoint point = NSMakePoint(NSWidth([[scrollView contentView] bounds]) - 5,
                              NSMidY([table rectOfRow: 1]));

  Click(window, table, point, clickCount);
  printf("  %s click right of the columns:%s selectedRow=%ld\n",
         clickCount == 1 ? "single" : "double",
         [[target takeEvents] UTF8String], (long)[table selectedRow]);
}

/* Returns NO if the control click failed.  With fit, an autoresizing table is
 * sized to fit first, so that its columns reach the edge of the clip view
 * before it is widened. */
static BOOL
Measure(const char *name, const CGFloat *widths, const CGFloat *maxWidths,
        NSUInteger count, NSInteger hidden, BOOL autoresize, BOOL fit)
{
  NSWindow *window;
  NSScrollView *scrollView;
  NSTableView *table;
  MeasureTarget *target = [MeasureTarget new];
  NSUInteger i;
  BOOL ok = YES;

  printf("\n%s\n", name);

  window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 700, 200)
                                       styleMask: NSTitledWindowMask
                                         backing: NSBackingStoreBuffered
                                           defer: NO];
  [window setReleasedWhenClosed: NO];
  scrollView = [[NSScrollView alloc]
    initWithFrame: NSMakeRect(0, 0, 400, 150)];
  table = [[NSTableView alloc]
    initWithFrame: [[scrollView contentView] bounds]];
#ifdef __APPLE__
  /* The default style of recent versions adds insets, which hide the basic
   * geometry. */
  if (@available(macOS 11.0, *))
    {
      [table setStyle: NSTableViewStylePlain];
    }
#endif
  /* Before hiding a column, which resizes others according to this. */
#ifdef __APPLE__
  [table setColumnAutoresizingStyle: autoresize
    ? NSTableViewUniformColumnAutoresizingStyle
    : NSTableViewNoColumnAutoresizing];
#else
  [table setAutoresizesAllColumnsToFit: autoresize];
#endif

  for (i = 0; i < count; i++)
    {
      NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier:
        [NSString stringWithFormat: @"%lu", (unsigned long)i]];

      [column setMinWidth: 10];
      [column setMaxWidth: maxWidths[i]];
      [column setWidth: widths[i]];
      [column setEditable: NO];
      [table addTableColumn: column];
      [column release];
    }
  if (hidden >= 0)
    {
      [[[table tableColumns] objectAtIndex: hidden] setHidden: YES];
    }
  [table setDataSource: (id)target];
  [table setTarget: target];
  [table setAction: @selector(action:)];
  [table setDoubleAction: @selector(doubleAction:)];
  [scrollView setDocumentView: table];
  [[window contentView] addSubview: scrollView];
  [window makeKeyAndOrderFront: nil];
#ifdef __APPLE__
  WaitUntilKey(window);
#endif
  [table reloadData];
  [window display];

  PrintGeometry("initial", scrollView, table);
  if (autoresize && fit)
    {
      [table sizeToFit];
      PrintGeometry("after sizeToFit", scrollView, table);
    }
  if (count > 0)
    {
      ok = ControlClick(window, table, target, 5);
    }
  ClickRightEdge(window, scrollView, table, target, 1);
  ClickRightEdge(window, scrollView, table, target, 2);
  if (count > 0 && !ControlClick(window, table, target, 0))
    {
      /* Clicks stopped working in between */
      ok = NO;
    }

  [scrollView setFrameSize: NSMakeSize(600, 150)];
  PrintGeometry("widened to 600", scrollView, table);
  [scrollView setFrameSize: NSMakeSize(150, 150)];
  PrintGeometry("narrowed to 150", scrollView, table);
  [scrollView setFrameSize: NSMakeSize(400, 150)];
  PrintGeometry("back to 400", scrollView, table);
  [table sizeLastColumnToFit];
  PrintGeometry("after sizeLastColumnToFit", scrollView, table);

  /* Whether adding or removing a column resizes the others, and whether a
   * column keeps the width it was given before it was added. */
  {
    NSTableColumn *column = [[NSTableColumn alloc]
      initWithIdentifier: @"added"];

    [column setMinWidth: 10];
    [column setMaxWidth: 1000];
    [column setWidth: 60];
    [column setEditable: NO];
    [table addTableColumn: column];
    PrintGeometry("added a 60 pt column", scrollView, table);
    [table removeTableColumn: column];
    PrintGeometry("removed it again", scrollView, table);
    [column release];
  }
  fflush(stdout);

  [window orderOut: nil];
  [table release];
  [scrollView release];
  [window release];
  [target release];
  return ok;
}

typedef struct
{
  const char *name;
  const char *title;
  BOOL capped;
  NSUInteger count;
  NSInteger hidden;
  BOOL fit;
} MeasureCase;

/* Keep in sync with MEASUREMENTS in CMakeLists.txt, which runs each case
 * (as fixed/<name> and autoresize/<name>) as a separate test. */
static const MeasureCase cases[] = {
  { "narrow", "Columns narrower than the clip view", NO, 3, -1, YES },
  { "unfitted", "Columns which never reached the edge of the clip view",
    NO, 3, -1, NO },
  { "capped", "Columns with maximum widths", YES, 3, -1, YES },
  { "last-hidden", "Last column hidden", YES, 3, 2, YES },
  { "middle-hidden", "Middle column hidden", YES, 3, 1, YES },
  { "no-columns", "No columns", YES, 0, -1, YES },
};

int
MeasureTables(NSString *name)
{
  const CGFloat widths[] = { 70, 50, 40 };
  const CGFloat capped[] = { 80, 70, 100 };
  const CGFloat uncapped[] = { 1000, 1000, 1000 };
  BOOL all = [name isEqualToString: @"all"];
  BOOL found = NO;
  BOOL ok = YES;
  int mode;
  NSUInteger i;

  /* Under CTest, stdout is a pipe: don't lose the output of a test which
   * times out. */
  setvbuf(stdout, NULL, _IONBF, 0);

  /* Not a BOOL loop variable: on arm64 macOS, BOOL is bool, and YES + 1 is
   * still YES. */
  for (mode = 0; mode < 2; mode++)
    {
      BOOL autoresize = (mode == 1);

      for (i = 0; i < sizeof(cases) / sizeof(cases[0]); i++)
        {
          NSString *caseName = [NSString stringWithFormat: @"%s/%s",
            autoresize ? "autoresize" : "fixed", cases[i].name];
          NSString *title;

          if (!all && ![name isEqualToString: caseName])
            {
              continue;
            }
          found = YES;
          title = [NSString stringWithFormat: @"[%@] %s", caseName,
            cases[i].title];
          if (!Measure([title UTF8String], widths,
                       cases[i].capped ? capped : uncapped, cases[i].count,
                       cases[i].hidden, autoresize, cases[i].fit))
            {
              ok = NO;
            }
        }
    }
  fflush(stdout);

  if (!found)
    {
      fprintf(stderr, "Unknown measurement '%s'; use all, fixed/<case> or "
              "autoresize/<case>\n", [name UTF8String]);
      return 2;
    }
  return ok ? 0 : 1;
}
