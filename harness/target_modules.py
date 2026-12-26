# SPDX-License-Identifier: Apache-2.0
"""The modules built with Nashi's compilers, shared by the build and baseline gate."""

TARGET_TOOLS = ("NashiRuntime", "ObjCRuntime", "CoreGraphics", "Foundation", "ImageIO", "CoreFoundation", "QuartzCore", "UIKit")
# Built in this order, AVFAudio before AVFoundation, which exports it.
TARGET_SWIFT_MODULES = ("Symbols", "CoreImage", "Combine", "CoreText", "SwiftUI", "NashiStore", "SwiftData", "UserNotifications", "AVFAudio",
                        "AVFoundation", "Network", "Security", "CryptoKit", "DeviceCheck", "NashiHost")
# Those of them built before QuartzCore and UIKit, which may import them.
TARGET_UIKIT_IMPORTS = ("Symbols", "CoreImage")
TARGET_EXECUTABLES = ("nashi",)
# The units of a build (harness/target-reuse.md), in the order they are made.
TARGET_UNITS = ("frameworks", *TARGET_UIKIT_IMPORTS, "QuartzCore", "NashiPublicSuffixes", "UIKit",
                *(module for module in TARGET_SWIFT_MODULES if module not in TARGET_UIKIT_IMPORTS), *TARGET_EXECUTABLES)
