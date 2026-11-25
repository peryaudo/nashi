// SPDX-License-Identifier: Apache-2.0
// What the compiler takes each condition to be for its target: one warning per condition, which
// toolchain/tests/test_target.py reads. Nothing here needs a standard library (-parse-stdlib).

#if os(iOS)
#warning("os(iOS)=true")
#else
#warning("os(iOS)=false")
#endif

#if os(anyAppleOS)
#warning("os(anyAppleOS)=true")
#else
#warning("os(anyAppleOS)=false")
#endif

#if os(Linux)
#warning("os(Linux)=true")
#else
#warning("os(Linux)=false")
#endif

#if os(Android)
#warning("os(Android)=true")
#else
#warning("os(Android)=false")
#endif

#if os(macOS)
#warning("os(macOS)=true")
#else
#warning("os(macOS)=false")
#endif

#if _runtime(_ObjC)
#warning("_runtime(_ObjC)=true")
#else
#warning("_runtime(_ObjC)=false")
#endif

#if _runtime(_Native)
#warning("_runtime(_Native)=true")
#else
#warning("_runtime(_Native)=false")
#endif

#if arch(arm64)
#warning("arch(arm64)=true")
#else
#warning("arch(arm64)=false")
#endif

#if arch(x86_64)
#warning("arch(x86_64)=true")
#else
#warning("arch(x86_64)=false")
#endif

#if targetEnvironment(simulator)
#warning("targetEnvironment(simulator)=true")
#else
#warning("targetEnvironment(simulator)=false")
#endif

#if _endian(little)
#warning("_endian(little)=true")
#else
#warning("_endian(little)=false")
#endif

#if _pointerBitWidth(_64)
#warning("_pointerBitWidth(_64)=true")
#else
#warning("_pointerBitWidth(_64)=false")
#endif
