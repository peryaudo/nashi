// SPDX-License-Identifier: Apache-2.0

#include "shim.h"

#include <pthread.h>
#include <string.h>

#include "cmark-gfm.h"
#include "cmark-gfm-core-extensions.h"

#define NASHI_EXPORT __attribute__((visibility("default")))

static void emit(nashi_markdown_run run, void *context, const char *text, unsigned styles, const char *destination) {
    if (text != NULL && text[0] != '\0')
        run(context, text, strlen(text), styles, destination);
}

/* The styles that every piece of text inside `node` has from nodes inside it. */
static unsigned shared_styles(cmark_node *node) {
    cmark_node *child = cmark_node_first_child(node);
    if (child == NULL)
        return 0;
    unsigned shared = ~0u;
    for (; child != NULL; child = cmark_node_next(child)) {
        unsigned styles = shared_styles(child);
        if (cmark_node_get_type(child) == CMARK_NODE_EMPH)
            styles |= NASHI_MARKDOWN_EMPHASIZED;
        else if (cmark_node_get_type(child) == CMARK_NODE_STRONG)
            styles |= NASHI_MARKDOWN_STRONG;
        else if (strcmp(cmark_node_get_type_string(child), "strikethrough") == 0)
            styles |= NASHI_MARKDOWN_STRIKETHROUGH;
        shared &= styles;
    }
    return shared;
}

NASHI_EXPORT int nashi_markdown_inline(const char *markdown, size_t length, nashi_markdown_run run, void *context) {
    static pthread_once_t once = PTHREAD_ONCE_INIT;
    pthread_once(&once, cmark_gfm_core_extensions_ensure_registered);
    int options = CMARK_OPT_DEFAULT | CMARK_OPT_PRESERVE_WHITESPACE;
    cmark_parser *parser = cmark_parser_new(options);
    cmark_syntax_extension *strikethrough = cmark_find_syntax_extension("strikethrough");
    if (parser == NULL || strikethrough == NULL || !cmark_parser_attach_syntax_extension(parser, strikethrough)) {
        if (parser != NULL)
            cmark_parser_free(parser);
        return -1;
    }
    cmark_parser_feed(parser, markdown, length);
    cmark_node *document = cmark_parser_finish(parser);
    cmark_parser_free(parser);
    if (document == NULL)
        return -1;
    cmark_iter *iterator = cmark_iter_new(document);
    int emphasized = 0, strong = 0, struck = 0, paragraphs = 0;
    const char *destination = NULL;
    unsigned link_styles = 0;
    cmark_event_type event;
    while ((event = cmark_iter_next(iterator)) != CMARK_EVENT_DONE) {
        cmark_node *node = cmark_iter_get_node(iterator);
        int entering = event == CMARK_EVENT_ENTER ? 1 : -1;
        unsigned styles = (emphasized ? NASHI_MARKDOWN_EMPHASIZED : 0) | (strong ? NASHI_MARKDOWN_STRONG : 0)
                          | (struck ? NASHI_MARKDOWN_STRIKETHROUGH : 0);
        /* A link's label has one style: a mark on part of it shows nothing. */
        if (destination != NULL)
            styles = link_styles;
        switch (cmark_node_get_type(node)) {
        case CMARK_NODE_PARAGRAPH:
            if (entering > 0 && paragraphs++ > 0)
                emit(run, context, "\n\n", 0, NULL);
            break;
        case CMARK_NODE_EMPH:
            emphasized += entering;
            break;
        case CMARK_NODE_STRONG:
            strong += entering;
            break;
        case CMARK_NODE_LINK:
            destination = entering > 0 ? cmark_node_get_url(node) : NULL;
            if (entering > 0)
                link_styles = styles | shared_styles(node);
            break;
        case CMARK_NODE_TEXT:
        case CMARK_NODE_HTML_INLINE:
            emit(run, context, cmark_node_get_literal(node), styles, destination);
            break;
        case CMARK_NODE_CODE:
            emit(run, context, cmark_node_get_literal(node), styles | NASHI_MARKDOWN_CODE, destination);
            break;
        case CMARK_NODE_SOFTBREAK:
        case CMARK_NODE_LINEBREAK:
            emit(run, context, "\n", styles, destination);
            break;
        default:
            if (strcmp(cmark_node_get_type_string(node), "strikethrough") == 0)
                struck += entering;
            break;
        }
    }
    cmark_iter_free(iterator);
    cmark_node_free(document);
    return 0;
}
