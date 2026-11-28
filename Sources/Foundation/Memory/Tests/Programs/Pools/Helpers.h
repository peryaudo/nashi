// SPDX-License-Identifier: Apache-2.0
// The declarations of the program Pools that main.swift sees. NSAutoreleasePool itself is no
// part of them: Swift has no such class.

#import <Foundation/Foundation.h>

// Runs every check and answers how many were made; prints a line for each that fails.
long FMPoolChecks(void);

// Each ends the process at a member that is unimplemented.
void FMReach(const char * _Nonnull what);
