// SPDX-License-Identifier: Apache-2.0
// The system's <sqlite3.h>, which this header stands before so that an Objective-C or C source
// that includes it links the library without naming it: lld, with which swiftc links for the
// target, reads what the pragma leaves in the object, but not clang's module autolinking.
#pragma comment(lib, "sqlite3")
#include_next <sqlite3.h>
