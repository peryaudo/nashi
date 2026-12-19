// SPDX-License-Identifier: Apache-2.0
extern void nashiStartAppTreeCapture(void);

__attribute__((constructor)) static void installCapture(void) {
    nashiStartAppTreeCapture();
}
