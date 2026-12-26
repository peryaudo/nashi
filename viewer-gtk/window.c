// SPDX-License-Identifier: Apache-2.0
// nashi-viewer-gtk <session directory>: a GTK 4 window on a running session. `nashi view` compiles
// and starts it. It prints "ready" when the first picture is shown.
#include <errno.h>
#include <fcntl.h>
#include <glib-unix.h>
#include <gtk/gtk.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#include "core.h"

typedef struct {
    const char *session;
    GMainLoop *loop;
    GtkWidget *window, *screen, *toolbar, *status;
    GtkIMContext *input_method;
    viewer_stream stream;
    viewer_picture picture;
    viewer_drag drag;
    double press_x, press_y;
    int socket;
    GByteArray *output;
    guint writing;
    int exit_status, shown;
} viewer;

static void quit(viewer *self, int status, const char *diagnostic) {
    if (diagnostic) fprintf(stderr, "nashi-viewer-gtk: %s\n", diagnostic);
    self->exit_status = status;
    g_main_loop_quit(self->loop);
}

// Sending never waits: what the app has no time to read yet stays here.
static gboolean flush(viewer *self) {
    while (self->output->len) {
        ssize_t count = send(self->socket, self->output->data, self->output->len, MSG_NOSIGNAL | MSG_DONTWAIT);
        if (count < 0 && errno == EINTR) continue;
        if (count < 0 && errno == EAGAIN) return TRUE;
        if (count <= 0) {
            g_byte_array_set_size(self->output, 0);
            return FALSE;  // The reading side reports the end.
        }
        g_byte_array_remove_range(self->output, 0, (guint)count);
    }
    return FALSE;
}

static gboolean writable(gint descriptor, GIOCondition condition, gpointer data) {
    viewer *self = data;
    (void)descriptor;
    (void)condition;
    if (flush(self)) return G_SOURCE_CONTINUE;
    self->writing = 0;
    return G_SOURCE_REMOVE;
}

static void transmit(viewer *self, const uint8_t *message, size_t length) {
    if (!length) return;
    g_byte_array_append(self->output, message, (guint)length);
    if (flush(self) && !self->writing)
        self->writing = g_unix_fd_add(self->socket, G_IO_OUT, writable, self);
}

static void fit_window(viewer *self) {
    double width = (double)self->picture.width / self->picture.scale;
    double height = (double)self->picture.height / self->picture.scale;
    int bar = 0, natural = 0;
    gtk_widget_measure(self->toolbar, GTK_ORIENTATION_VERTICAL, -1, &bar, &natural, NULL, NULL);
    GdkSurface *surface = gtk_native_get_surface(GTK_NATIVE(self->window));
    GdkMonitor *monitor = surface
        ? gdk_display_get_monitor_at_surface(gdk_display_get_default(), surface) : NULL;
    double factor = 1;
    if (monitor) {
        GdkRectangle area;
        gdk_monitor_get_geometry(monitor, &area);
        factor = MIN(factor, MIN(area.width / width, (area.height - natural - 100) / height));
        if (!(factor > 0.1)) factor = 0.1;
    }
    gtk_window_set_default_size(GTK_WINDOW(self->window), (int)(width * factor), (int)(height * factor) + natural);
}

static void show(viewer *self, const viewer_message *message) {
    viewer_picture previous = self->picture;
    self->picture = message->picture;
    GBytes *bytes = g_bytes_new(message->data, message->length);
    GdkTexture *texture = gdk_memory_texture_new((int)self->picture.width, (int)self->picture.height,
                                                 GDK_MEMORY_R8G8B8A8, bytes, (gsize)self->picture.width * 4);
    gtk_picture_set_paintable(GTK_PICTURE(self->screen), GDK_PAINTABLE(texture));
    g_object_unref(texture);
    g_bytes_unref(bytes);
    if (previous.width != self->picture.width || previous.height != self->picture.height) fit_window(self);
    if (!self->shown) {
        self->shown = 1;
        printf("ready\n");
        fflush(stdout);
    }
}

static gboolean readable(gint descriptor, GIOCondition condition, gpointer data) {
    viewer *self = data;
    (void)condition;
    uint8_t buffer[65536];
    for (;;) {
        ssize_t count = recv(descriptor, buffer, sizeof buffer, MSG_DONTWAIT);
        if (count < 0 && errno == EINTR) continue;
        if (count < 0 && errno == EAGAIN) return G_SOURCE_CONTINUE;
        if (count <= 0) {
            quit(self, 0, "the session ended");
            return G_SOURCE_REMOVE;
        }
        if (viewer_append(&self->stream, buffer, (size_t)count)) {
            quit(self, 1, "out of memory");
            return G_SOURCE_REMOVE;
        }
        viewer_message message;
        int kind;
        while ((kind = viewer_next(&self->stream, &message)) != VIEWER_NEED_MORE) {
            if (kind == VIEWER_PICTURE) {
                show(self, &message);
                static const uint8_t ready = 1;
                transmit(self, &ready, 1);
                continue;
            }
            if (kind == VIEWER_DIAGNOSTIC)
                fprintf(stderr, "nashi-viewer-gtk: %.*s\n", (int)message.length, (const char *)message.data);
            quit(self, 1, kind == VIEWER_BROKEN ? "the session sent what the live stream has not" : NULL);
            return G_SOURCE_REMOVE;
        }
    }
}

static double now(void) {
    return g_get_monotonic_time() / 1e6;
}

static void drag_begin(GtkGestureDrag *gesture, double x, double y, viewer *self) {
    (void)gesture;
    uint8_t message[VIEWER_TOUCH_BYTES];
    gtk_widget_grab_focus(self->screen);
    self->press_x = x;
    self->press_y = y;
    transmit(self, message, viewer_press(&self->drag, &self->picture, gtk_widget_get_width(self->screen),
                                         gtk_widget_get_height(self->screen), x, y, now(), message));
}

static void drag_update(GtkGestureDrag *gesture, double x, double y, viewer *self) {
    (void)gesture;
    uint8_t message[VIEWER_TOUCH_BYTES];
    transmit(self, message, viewer_drag_to(&self->drag, &self->picture, gtk_widget_get_width(self->screen),
                                           gtk_widget_get_height(self->screen), self->press_x + x,
                                           self->press_y + y, now(), message));
}

static void drag_end(GtkGestureDrag *gesture, double x, double y, viewer *self) {
    uint8_t message[VIEWER_TOUCH_BYTES];
    drag_update(gesture, x, y, self);
    transmit(self, message, viewer_release(&self->drag, 0, now(), message));
}

static void drag_cancel(GtkGesture *gesture, GdkEventSequence *sequence, viewer *self) {
    (void)gesture;
    (void)sequence;
    uint8_t message[VIEWER_TOUCH_BYTES];
    transmit(self, message, viewer_release(&self->drag, 1, now(), message));
}

static void type_text(viewer *self, const char *text) {
    size_t length = strlen(text);
    while (length) {
        size_t part = viewer_text_chunk(text, length);
        if (!part) return;
        uint8_t message[VIEWER_KEY_BYTES];
        for (int action = 1; action <= 2; action++)
            transmit(self, message, viewer_key_message(message, action, text, part));
        text += part;
        length -= part;
    }
}

static void committed(GtkIMContext *context, const char *text, viewer *self) {
    (void)context;
    type_text(self, text);
}

static gboolean key_pressed(GtkEventControllerKey *controller, guint keyval, guint keycode, GdkModifierType state,
                            viewer *self) {
    (void)controller;
    (void)keycode;
    if (state & GDK_CONTROL_MASK && (keyval == GDK_KEY_w || keyval == GDK_KEY_q)) {
        gtk_window_close(GTK_WINDOW(self->window));
        return TRUE;
    }
    const char *text = viewer_special_key(keyval);
    if (!text || state & (GDK_CONTROL_MASK | GDK_ALT_MASK)) return FALSE;
    type_text(self, text);
    return TRUE;
}

static gboolean close_requested(GtkWindow *window, viewer *self) {
    (void)window;
    quit(self, 0, NULL);
    return TRUE;
}

// A control request waits for the app, so it has a thread of its own.
typedef struct {
    viewer *self;
    int request;
    const char *payload;
    char diagnostic[256];
    int failed;
} control;

static gboolean answered(gpointer data) {
    control *request = data;
    gtk_label_set_text(GTK_LABEL(request->self->status), request->failed ? request->diagnostic : "");
    gtk_widget_set_visible(request->self->status, request->failed);
    g_free(request);
    return G_SOURCE_REMOVE;
}

static gpointer ask(gpointer data) {
    control *request = data;
    request->failed = viewer_request(request->self->session, request->request, request->payload,
                                     request->diagnostic, sizeof request->diagnostic);
    g_idle_add(answered, request);
    return NULL;
}

typedef struct {
    const char *label;
    int request;
    const char *payload;
} command;

// docs/spec/NashiHost/SessionRequests.md: appearance 15 and 16, orientation 17 and 18, clock 20.
static const command commands[] = {
    {"_Light", 15, NULL},       {"_Dark", 16, NULL},
    {"_Portrait", 17, NULL},    {"L_andscape", 18, NULL},
    {"_Settled", 20, "mode settled"}, {"_Manual", 20, "mode manual"}, {"_Realtime", 20, "mode realtime"},
};

static void clicked(GtkButton *button, viewer *self) {
    const command *chosen = g_object_get_data(G_OBJECT(button), "command");
    control *request = g_new0(control, 1);
    request->self = self;
    request->request = chosen->request;
    request->payload = chosen->payload;
    g_thread_unref(g_thread_new("request", ask, request));
}

// Two rows, to be no wider than a phone's screen: the device above, its clock below.
static GtkWidget *make_toolbar(viewer *self) {
    GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4), *row = NULL, *group = NULL;
    int previous = -1;
    for (size_t index = 0; index < G_N_ELEMENTS(commands); index++) {
        // Requests 15 and 16, 17 and 18, and those of 20 are one group each.
        if ((commands[index].request + 1) / 2 != previous) {
            previous = (commands[index].request + 1) / 2;
            if (!row || commands[index].request == 20) {
                row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 6);
                gtk_widget_set_halign(row, GTK_ALIGN_CENTER);
                gtk_box_append(GTK_BOX(bar), row);
            }
            group = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
            gtk_widget_add_css_class(group, "linked");
            gtk_box_append(GTK_BOX(row), group);
        }
        GtkWidget *button = gtk_button_new_with_mnemonic(commands[index].label);
        // The keys belong to the app.
        gtk_widget_set_focusable(button, FALSE);
        gtk_widget_set_focus_on_click(button, FALSE);
        g_object_set_data(G_OBJECT(button), "command", (gpointer)&commands[index]);
        g_signal_connect(button, "clicked", G_CALLBACK(clicked), self);
        gtk_box_append(GTK_BOX(group), button);
    }
    return bar;
}

static void make_window(viewer *self) {
    self->window = gtk_window_new();
    gtk_window_set_title(GTK_WINDOW(self->window), "Nashi");
    gtk_window_set_default_size(GTK_WINDOW(self->window), 402, 874);
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    self->toolbar = make_toolbar(self);
    self->screen = gtk_picture_new();
    gtk_picture_set_content_fit(GTK_PICTURE(self->screen), GTK_CONTENT_FIT_CONTAIN);
    gtk_picture_set_can_shrink(GTK_PICTURE(self->screen), TRUE);
    gtk_widget_set_hexpand(self->screen, TRUE);
    gtk_widget_set_vexpand(self->screen, TRUE);
    gtk_widget_set_focusable(self->screen, TRUE);
    self->status = gtk_label_new("");
    gtk_label_set_ellipsize(GTK_LABEL(self->status), PANGO_ELLIPSIZE_END);
    gtk_widget_set_visible(self->status, FALSE);
    gtk_box_append(GTK_BOX(box), self->toolbar);
    gtk_box_append(GTK_BOX(box), self->screen);
    gtk_box_append(GTK_BOX(box), self->status);
    gtk_window_set_child(GTK_WINDOW(self->window), box);

    GtkGesture *drag = gtk_gesture_drag_new();
    g_signal_connect(drag, "drag-begin", G_CALLBACK(drag_begin), self);
    g_signal_connect(drag, "drag-update", G_CALLBACK(drag_update), self);
    g_signal_connect(drag, "drag-end", G_CALLBACK(drag_end), self);
    g_signal_connect(drag, "cancel", G_CALLBACK(drag_cancel), self);
    gtk_widget_add_controller(self->screen, GTK_EVENT_CONTROLLER(drag));

    self->input_method = gtk_im_multicontext_new();
    gtk_im_context_set_client_widget(self->input_method, self->screen);
    g_signal_connect(self->input_method, "commit", G_CALLBACK(committed), self);
    GtkEventController *keys = gtk_event_controller_key_new();
    gtk_event_controller_set_propagation_phase(keys, GTK_PHASE_CAPTURE);
    gtk_event_controller_key_set_im_context(GTK_EVENT_CONTROLLER_KEY(keys), self->input_method);
    g_signal_connect(keys, "key-pressed", G_CALLBACK(key_pressed), self);
    gtk_widget_add_controller(self->window, keys);

    g_signal_connect(self->window, "close-request", G_CALLBACK(close_requested), self);
    gtk_window_present(GTK_WINDOW(self->window));
    gtk_widget_grab_focus(self->screen);
    gtk_im_context_focus_in(self->input_method);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: nashi-viewer-gtk <session directory>\n");
        return 2;
    }
    if (!gtk_init_check()) {
        fprintf(stderr, "nashi-viewer-gtk: no display: set DISPLAY or WAYLAND_DISPLAY\n");
        return 1;
    }
    viewer self = {.session = argv[1], .output = g_byte_array_new()};
    char diagnostic[256];
    self.socket = viewer_connect(self.session, diagnostic, sizeof diagnostic);
    if (self.socket < 0) {
        fprintf(stderr, "nashi-viewer-gtk: %s\n", diagnostic);
        return 1;
    }
    self.loop = g_main_loop_new(NULL, FALSE);
    make_window(&self);
    static const uint8_t live = 14;
    transmit(&self, &live, 1);
    g_unix_fd_add(self.socket, G_IO_IN | G_IO_HUP | G_IO_ERR, readable, &self);
    g_main_loop_run(self.loop);
    close(self.socket);
    viewer_free(&self.stream);
    return self.exit_status;
}
