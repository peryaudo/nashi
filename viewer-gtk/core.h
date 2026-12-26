// SPDX-License-Identifier: Apache-2.0
// What nashi-viewer-gtk does apart from its window: the live protocol, the mapping of the window's
// coordinates and keys, and the control requests of the toolbar. It needs no GTK.
// Wire format: docs/spec/NashiHost/SessionRequests.md.
#ifndef NASHI_VIEWER_CORE_H
#define NASHI_VIEWER_CORE_H

#include <stddef.h>
#include <stdint.h>

enum { VIEWER_TOUCH_BYTES = 27, VIEWER_TEXT_LIMIT = 1024, VIEWER_KEY_BYTES = VIEWER_TEXT_LIMIT + 4 };
enum { VIEWER_BEGAN = 1, VIEWER_MOVED, VIEWER_ENDED, VIEWER_CANCELLED };

typedef struct {
    uint32_t width, height, scale;
    double x, y;  // The screen point of the upper left pixel.
} viewer_picture;

// The bytes of the live stream not yet read as messages. Start with all zero.
typedef struct {
    uint8_t *bytes;
    size_t count, capacity, used;
} viewer_stream;

enum { VIEWER_BROKEN = -1, VIEWER_NEED_MORE, VIEWER_PICTURE, VIEWER_DIAGNOSTIC };

typedef struct {
    viewer_picture picture;
    const uint8_t *data;  // The pixels, or the diagnostic's text; valid until the next call.
    size_t length;
} viewer_message;

int viewer_append(viewer_stream *stream, const uint8_t *data, size_t length);
int viewer_next(viewer_stream *stream, viewer_message *message);
void viewer_free(viewer_stream *stream);

// The screen point of a place in a view of the given size, which shows the picture as large as
// fits, centered. 1: the place is on the picture; 0: beside it; -1: there is no such point.
int viewer_point(const viewer_picture *picture, double view_width, double view_height, double x, double y,
                 double *point_x, double *point_y);

size_t viewer_touch_message(uint8_t out[VIEWER_TOUCH_BYTES], int phase, double x, double y, double time);
size_t viewer_key_message(uint8_t out[VIEWER_KEY_BYTES], int action, const char *text, size_t length);
// The length of the first part of `text` that one key message holds, cut between characters.
size_t viewer_text_chunk(const char *text, size_t length);
// The text of a key that the input method does not make text of, by its X keysym; NULL for any other.
const char *viewer_special_key(unsigned keysym);

// The mouse's one finger. Start with all zero. Each call returns the length of the message to send.
typedef struct {
    int down;
    double x, y;
} viewer_drag;

size_t viewer_press(viewer_drag *drag, const viewer_picture *picture, double view_width, double view_height,
                    double x, double y, double time, uint8_t out[VIEWER_TOUCH_BYTES]);
size_t viewer_drag_to(viewer_drag *drag, const viewer_picture *picture, double view_width, double view_height,
                      double x, double y, double time, uint8_t out[VIEWER_TOUCH_BYTES]);
size_t viewer_release(viewer_drag *drag, int cancelled, double time, uint8_t out[VIEWER_TOUCH_BYTES]);

// Connects to the session's control socket. -1 with a diagnostic on failure.
int viewer_connect(const char *session_directory, char *diagnostic, size_t size);
// Sends one control request, with the payload where it has one, and reads its answer. 0 on success.
int viewer_request(const char *session_directory, int request, const char *payload, char *diagnostic, size_t size);

#endif
