// SPDX-License-Identifier: Apache-2.0

#include <_foundation_unicode/udata.h>
#include <_foundation_unicode/ures.h>
#include <pthread.h>

// ICU's nested resource lookup follows explicit parents and resource aliases.
extern UResourceBundle *ures_openNoDefault(const char *, const char *, UErrorCode *);
extern UResourceBundle *ures_getByKeyWithFallback(const UResourceBundle *, const char *,
                                                 UResourceBundle *, UErrorCode *);

extern const char nashi_apple_unit[];
extern const char nashi_apple_rbnf[];
extern const char nashi_apple_locales[];

static UErrorCode registration;
static UErrorCode localesRegistration;
static pthread_once_t registerOnce = PTHREAD_ONCE_INIT;

static void registerData(void) {
    udata_setAppData("nashi_apple_unit", nashi_apple_unit, &registration);
    udata_setAppData("nashi_apple_rbnf", nashi_apple_rbnf, &registration);
    udata_setAppData("nashi_apple_locales", nashi_apple_locales, &localesRegistration);
}

UResourceBundle *nashi_apple_icu_resource(const char *locale, const char *path, int32_t kind) {
    pthread_once(&registerOnce, registerData);
    const char *packageName;
    switch (kind) {
        case 0: packageName = "nashi_apple_unit"; break;
        case 1: packageName = "nashi_apple_rbnf"; break;
        case 2: packageName = "nashi_apple_locales"; break;
        default: return NULL;
    }
    if (U_FAILURE(kind == 2 ? localesRegistration : registration)) {
        return NULL;
    }

    UErrorCode status = U_ZERO_ERROR;
    UResourceBundle *localeBundle = ures_openNoDefault(packageName, locale, &status);
    UResourceBundle *result = NULL;
    if (U_SUCCESS(status) && localeBundle) {
        result = ures_getByKeyWithFallback(localeBundle, path, NULL, &status);
    }
    ures_close(localeBundle);
    if (U_FAILURE(status)) {
        ures_close(result);
        return NULL;
    }
    return result;
}
