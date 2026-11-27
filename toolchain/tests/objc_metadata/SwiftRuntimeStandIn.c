// SPDX-License-Identifier: Apache-2.0
// Stands in for the Swift runtime of the Nashi target, which does not exist yet (toolchain/README.md),
// in the test of toolchain/tests/test_objc_metadata.py. The metadata of a Swift class that derives
// from an Objective-C class names one symbol of that runtime, the value witness table of an
// Objective-C object reference ($sBOWV), which only the Swift runtime reads. Nothing in the test
// reads it; the symbol is here so that the image links. The test of the driver links this file as
// the libswiftCore.so of its resource directory.

const void *const $sBOWV[1] = { 0 };
