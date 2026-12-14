// SPDX-License-Identifier: Apache-2.0
// Localized selector comparisons from docs/spec/Foundation/NSSortDescriptor.md.

#include <_foundation_unicode/ucol.h>
#include <stdlib.h>

int32_t _NashiSortCompareLocalized(const char *locale, const char *lhs, int32_t lhsCount,
                                   const char *rhs, int32_t rhsCount, _Bool caseInsensitive,
                                   _Bool numeric) {
    UErrorCode status = U_ZERO_ERROR;
    UCollator *collator = ucol_open(locale, &status);
    if (U_FAILURE(status) || !collator) abort();

    if (caseInsensitive) ucol_setStrength(collator, UCOL_SECONDARY);
    if (numeric) ucol_setAttribute(collator, UCOL_NUMERIC_COLLATION, UCOL_ON, &status);
    UCollationResult result = ucol_strcollUTF8(collator, lhs, lhsCount, rhs, rhsCount, &status);
    ucol_close(collator);
    if (U_FAILURE(status)) abort();
    return result;
}
