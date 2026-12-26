// SPDX-License-Identifier: Apache-2.0
// The optional libheif (ADR-0389): Sources/ObjCRuntime/build-frameworks defines NASHI_HAVE_LIBHEIF
// and links the library where pkg-config finds it.
#ifdef NASHI_HAVE_LIBHEIF
#include <libheif/heif.h>

static inline int nashi_heif_present(void) { return heif_get_version_number() != 0; }
#else
static inline int nashi_heif_present(void) { return 0; }
#endif
