/* Minimal assertions, shared by all behavior tests. Each test is one program: it prints what it observes, and exits
 * with a non-zero status if any check failed. */
#include <stdio.h>

static int failures = 0;

#define OBSERVE(...) \
    do { printf("      %s\n", [[NSString stringWithFormat: __VA_ARGS__] UTF8String]); fflush(stdout); } while (0)

#define CHECK(condition, description) \
    do { \
        BOOL passed_ = (condition) ? YES : NO; \
        printf("%s  %s\n", passed_ ? "PASS" : "FAIL", [(description) UTF8String]); \
        fflush(stdout); \
        if (!passed_) failures++; \
    } while (0)

#define TEST_RESULT (failures == 0 ? 0 : 1)
