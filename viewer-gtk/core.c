// SPDX-License-Identifier: Apache-2.0
#define _GNU_SOURCE
#include "core.h"

#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/un.h>
#include <unistd.h>

// Far beyond any screen; the server refuses more.
static const double NUMBER_LIMIT = 1000000.0;
static const uint32_t SIDE_LIMIT = 16384, SCALE_LIMIT = 16;
static const size_t PIXEL_LIMIT = (size_t)1 << 28, DIAGNOSTIC_LIMIT = 65536;

static uint32_t read32(const uint8_t *bytes) {
    return (uint32_t)bytes[0] << 24 | (uint32_t)bytes[1] << 16 | (uint32_t)bytes[2] << 8 | bytes[3];
}

static double read_double(const uint8_t *bytes) {
    uint64_t bits = (uint64_t)read32(bytes) << 32 | read32(bytes + 4);
    double value;
    memcpy(&value, &bits, sizeof value);
    return value;
}

static void write_double(uint8_t *out, double value) {
    uint64_t bits;
    memcpy(&bits, &value, sizeof bits);
    for (int index = 0; index < 8; index++) out[index] = (uint8_t)(bits >> (56 - 8 * index));
}

int viewer_append(viewer_stream *stream, const uint8_t *data, size_t length) {
    if (stream->used) {
        memmove(stream->bytes, stream->bytes + stream->used, stream->count - stream->used);
        stream->count -= stream->used;
        stream->used = 0;
    }
    if (length > stream->capacity - stream->count) {
        size_t capacity = stream->capacity ? stream->capacity : 65536;
        while (capacity - stream->count < length) capacity *= 2;
        uint8_t *bytes = realloc(stream->bytes, capacity);
        if (!bytes) return -1;
        stream->bytes = bytes;
        stream->capacity = capacity;
    }
    memcpy(stream->bytes + stream->count, data, length);
    stream->count += length;
    return 0;
}

int viewer_next(viewer_stream *stream, viewer_message *message) {
    const uint8_t *bytes = stream->bytes + stream->used;
    size_t count = stream->count - stream->used, header, length;
    if (count < 5) return VIEWER_NEED_MORE;
    // An error response has the status 1 and a 64-bit length, whose upper half is zero; no picture
    // is zero pixels wide.
    int refused = bytes[0] == 1 && read32(bytes + 1) == 0;
    int kind;
    if (refused || bytes[0] == 2) {
        header = refused ? 9 : 5;
        if (count < header) return VIEWER_NEED_MORE;
        length = read32(bytes + header - 4);
        if (length > DIAGNOSTIC_LIMIT) return VIEWER_BROKEN;
        kind = VIEWER_DIAGNOSTIC;
    } else if (bytes[0] == 1) {
        header = 29;
        if (count < header) return VIEWER_NEED_MORE;
        viewer_picture *picture = &message->picture;
        picture->width = read32(bytes + 1);
        picture->height = read32(bytes + 5);
        picture->scale = read32(bytes + 9);
        picture->x = read_double(bytes + 13);
        picture->y = read_double(bytes + 21);
        if (picture->width > SIDE_LIMIT || !picture->height || picture->height > SIDE_LIMIT || !picture->scale
            || picture->scale > SCALE_LIMIT || (size_t)picture->width * picture->height > PIXEL_LIMIT / 4
            || !(fabs(picture->x) <= NUMBER_LIMIT) || !(fabs(picture->y) <= NUMBER_LIMIT))
            return VIEWER_BROKEN;
        length = (size_t)picture->width * picture->height * 4;
        kind = VIEWER_PICTURE;
    } else {
        return VIEWER_BROKEN;
    }
    if (count - header < length) return VIEWER_NEED_MORE;
    message->data = bytes + header;
    message->length = length;
    stream->used += header + length;
    return kind;
}

void viewer_free(viewer_stream *stream) {
    free(stream->bytes);
    memset(stream, 0, sizeof *stream);
}

static double limited(double value) {
    return value > NUMBER_LIMIT ? NUMBER_LIMIT : value < -NUMBER_LIMIT ? -NUMBER_LIMIT : value;
}

int viewer_point(const viewer_picture *picture, double view_width, double view_height, double x, double y,
                 double *point_x, double *point_y) {
    if (!picture->width || !picture->height || !picture->scale || !(view_width > 0) || !(view_height > 0)
        || !isfinite(view_width) || !isfinite(view_height) || !isfinite(x) || !isfinite(y))
        return -1;
    double fit = fmin(view_width / picture->width, view_height / picture->height);
    double pixel_x = (x - (view_width - picture->width * fit) / 2) / fit;
    double pixel_y = (y - (view_height - picture->height * fit) / 2) / fit;
    if (!isfinite(pixel_x) || !isfinite(pixel_y)) return -1;
    *point_x = limited(picture->x + pixel_x / picture->scale);
    *point_y = limited(picture->y + pixel_y / picture->scale);
    return pixel_x >= 0 && pixel_y >= 0 && pixel_x < picture->width && pixel_y < picture->height;
}

size_t viewer_touch_message(uint8_t out[VIEWER_TOUCH_BYTES], int phase, double x, double y, double time) {
    out[0] = 4;
    out[1] = (uint8_t)phase;
    out[2] = 0;
    write_double(out + 3, x);
    write_double(out + 11, y);
    write_double(out + 19, time);
    return VIEWER_TOUCH_BYTES;
}

size_t viewer_key_message(uint8_t out[VIEWER_KEY_BYTES], int action, const char *text, size_t length) {
    if (!length || length > VIEWER_TEXT_LIMIT) return 0;
    out[0] = 3;
    out[1] = (uint8_t)action;
    out[2] = (uint8_t)(length >> 8);
    out[3] = (uint8_t)length;
    memcpy(out + 4, text, length);
    return length + 4;
}

size_t viewer_text_chunk(const char *text, size_t length) {
    if (length <= VIEWER_TEXT_LIMIT) return length;
    size_t end = VIEWER_TEXT_LIMIT;
    while (end && ((unsigned char)text[end] & 0xC0) == 0x80) end--;
    return end;
}

const char *viewer_special_key(unsigned keysym) {
    switch (keysym) {
    case 0xff08: return "\b";                              // BackSpace
    case 0xff0d: case 0xff8d: case 0xfe34: return "\n";    // Return, KP_Enter, ISO_Enter
    case 0xff09: case 0xff89: return "\t";                 // Tab, KP_Tab
    default: return NULL;
    }
}

static size_t touch(viewer_drag *drag, int phase, double time, uint8_t out[VIEWER_TOUCH_BYTES]) {
    return viewer_touch_message(out, phase, drag->x, drag->y, time);
}

size_t viewer_press(viewer_drag *drag, const viewer_picture *picture, double view_width, double view_height,
                    double x, double y, double time, uint8_t out[VIEWER_TOUCH_BYTES]) {
    double point_x, point_y;
    if (drag->down || viewer_point(picture, view_width, view_height, x, y, &point_x, &point_y) != 1) return 0;
    drag->down = 1;
    drag->x = point_x;
    drag->y = point_y;
    return touch(drag, VIEWER_BEGAN, time, out);
}

size_t viewer_drag_to(viewer_drag *drag, const viewer_picture *picture, double view_width, double view_height,
                      double x, double y, double time, uint8_t out[VIEWER_TOUCH_BYTES]) {
    double point_x, point_y;
    if (!drag->down || viewer_point(picture, view_width, view_height, x, y, &point_x, &point_y) < 0
        || (point_x == drag->x && point_y == drag->y))
        return 0;
    drag->x = point_x;
    drag->y = point_y;
    return touch(drag, VIEWER_MOVED, time, out);
}

size_t viewer_release(viewer_drag *drag, int cancelled, double time, uint8_t out[VIEWER_TOUCH_BYTES]) {
    if (!drag->down) return 0;
    drag->down = 0;
    return touch(drag, cancelled ? VIEWER_CANCELLED : VIEWER_ENDED, time, out);
}

int viewer_connect(const char *session_directory, char *diagnostic, size_t size) {
    // Through a directory descriptor the address stays short however deep the session is.
    int directory = open(session_directory, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (directory < 0) {
        snprintf(diagnostic, size, "%s: %s", session_directory, strerror(errno));
        return -1;
    }
    struct sockaddr_un address = {.sun_family = AF_UNIX};
    snprintf(address.sun_path, sizeof address.sun_path, "/proc/self/fd/%d/requests.sock", directory);
    int descriptor = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    int connected = descriptor >= 0 && connect(descriptor, (struct sockaddr *)&address, sizeof address) == 0;
    if (!connected) {
        snprintf(diagnostic, size, "cannot connect to the session: %s", strerror(errno));
        if (descriptor >= 0) close(descriptor);
    }
    close(directory);
    return connected ? descriptor : -1;
}

static int receive_all(int descriptor, uint8_t *bytes, size_t length) {
    while (length) {
        ssize_t count = recv(descriptor, bytes, length, 0);
        if (count < 0 && errno == EINTR) continue;
        if (count <= 0) return -1;
        bytes += count;
        length -= (size_t)count;
    }
    return 0;
}

int viewer_request(const char *session_directory, int request, const char *payload, char *diagnostic, size_t size) {
    int descriptor = viewer_connect(session_directory, diagnostic, size);
    if (descriptor < 0) return -1;
    struct timeval limit = {.tv_sec = 30};
    setsockopt(descriptor, SOL_SOCKET, SO_RCVTIMEO, &limit, sizeof limit);
    setsockopt(descriptor, SOL_SOCKET, SO_SNDTIMEO, &limit, sizeof limit);
    uint8_t message[69] = {(uint8_t)request};
    size_t length = 1;
    if (payload) {
        size_t count = strlen(payload);
        if (!count || count > sizeof message - 5) {
            snprintf(diagnostic, size, "invalid request payload");
            close(descriptor);
            return -1;
        }
        message[4] = (uint8_t)count;
        memcpy(message + 5, payload, count);
        length = count + 5;
    }
    uint8_t header[9];
    int status = -1;
    if (send(descriptor, message, length, MSG_NOSIGNAL) != (ssize_t)length
        || receive_all(descriptor, header, sizeof header) || header[0] > 1) {
        snprintf(diagnostic, size, "the session gave no answer");
    } else if (header[0] == 0) {
        status = 0;
    } else {
        size_t count = read32(header + 5);
        if (count >= size) count = size - 1;
        if (receive_all(descriptor, (uint8_t *)diagnostic, count))
            snprintf(diagnostic, size, "the session gave no answer");
        else
            diagnostic[count] = '\0';
    }
    close(descriptor);
    return status;
}
