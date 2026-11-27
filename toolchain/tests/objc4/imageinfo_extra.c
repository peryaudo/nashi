// SPDX-License-Identifier: Apache-2.0
// An object file whose objc_imageinfo entry has none of the flags the compiler sets, as one
// compiled by an older compiler would (IMAGEINFO_OLD); an entry of a version the runtime does
// not know (IMAGEINFO_VERSION); half an entry (IMAGEINFO_HALF). See imageinfo.m.

#if defined(IMAGEINFO_OLD)
__attribute__((section("objc_imageinfo"), used)) static const unsigned entry[2] = { 0, 0 };
#elif defined(IMAGEINFO_VERSION)
__attribute__((section("objc_imageinfo"), used)) static const unsigned entry[2] = { 7, 0 };
#elif defined(IMAGEINFO_HALF)
__attribute__((section("objc_imageinfo"), used)) static const unsigned entry[1] = { 0 };
#else
#error define which entry to make
#endif
