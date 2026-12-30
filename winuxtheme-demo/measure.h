/* Prints table geometry and click behaviour to standard output, for one case
 * (e.g. fixed/narrow) or for all of them.  Returns the exit status: 0, 1 if
 * clicking a column didn't select its row, or 2 for an unknown case. */
int MeasureTables(NSString *name);
