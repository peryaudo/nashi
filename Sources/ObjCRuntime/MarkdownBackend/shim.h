// SPDX-License-Identifier: Apache-2.0
// Nashi's C interface to the inline Markdown of swift-cmark (ThirdParty/swift-cmark), for the
// texts of SwiftUI (docs/spec/SwiftUI/TextContents.md).

#ifndef NASHI_MARKDOWN_H
#define NASHI_MARKDOWN_H

#include <stddef.h>

enum {
    NASHI_MARKDOWN_EMPHASIZED = 1,
    NASHI_MARKDOWN_STRONG = 2,
    NASHI_MARKDOWN_STRIKETHROUGH = 4,
    NASHI_MARKDOWN_CODE = 8
};

/* One stretch of the text in one style: `length` bytes of UTF-8, the styles above, and the
   destination of the link it is in, NULL outside a link. */
typedef void (*nashi_markdown_run)(void *context, const char *text, size_t length,
                                   unsigned styles, const char *destination);

/* Parses `length` bytes of UTF-8 as inline Markdown with its white space kept, and hands the
   stretches to `run` in order. Returns 0, or -1 where the parser could not be made. */
int nashi_markdown_inline(const char *markdown, size_t length, nashi_markdown_run run, void *context);

#endif
