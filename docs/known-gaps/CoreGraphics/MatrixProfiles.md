<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/MatrixProfiles

RGB ICC profiles outside the supported sRGB and Display P3 matrix and transfer
curve combinations lack conversion. Drawing a CGImage with such a profile,
including one decoded from HEIC, traps with an unsupported RGB ICC profile
diagnostic. Decoding a PNG or JPEG with an unsupported ICC profile traps with
an unsupported ICC profile diagnostic. General conversion from the embedded
colorants and curves belongs to CoreGraphics/MatrixProfiles.
