// SPDX-License-Identifier: Apache-2.0
#include <dlfcn.h>
#include <signal.h>
#include <sqlite3.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// Follow the actual SwiftData connection without adding fault injection to the store.
int sqlite3_step(sqlite3_stmt *statement) {
    static int (*step)(sqlite3_stmt *);
    static int writes;
    if (step == NULL) {
        step = dlsym(RTLD_NEXT, "sqlite3_step");
        if (step == NULL) _exit(125);
    }
    const char *sql = sqlite3_sql(statement);
    const char *stopArgument = getenv("NASHI_TEST_SAVE_STOP");
    int stop = stopArgument == NULL ? 0 : atoi(stopArgument);
    // Spill dirty pages before commit so interruption also tests hot-journal recovery.
    if (stop != 0 && strcmp(sql, "BEGIN IMMEDIATE") == 0 &&
        sqlite3_exec(sqlite3_db_handle(statement), "PRAGMA cache_size = 4", NULL, NULL, NULL) != SQLITE_OK)
        _exit(125);
    int commit = strcmp(sql, "COMMIT") == 0;
    if (writes != 0 && commit && stop == 19) kill(getpid(), SIGKILL);
    int result = step(statement);
    if (getenv("NASHI_TEST_TRACE_READS") != NULL && result == SQLITE_DONE &&
        strncmp(sql, "SELECT token, saved_order,", strlen("SELECT token, saved_order,")) == 0) {
        fputs("entity row scan\n", stderr);
    }
    if (result == SQLITE_DONE && stop != 0) {
        if (strncmp(sql, "INSERT INTO entity_", strlen("INSERT INTO entity_")) == 0 && ++writes == stop)
            kill(getpid(), SIGKILL);
        if (writes != 0 && commit && stop == 20) kill(getpid(), SIGKILL);
    }
    return result;
}
