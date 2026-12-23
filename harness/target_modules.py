# SPDX-License-Identifier: Apache-2.0
"""The modules built with Nashi's compilers, shared by the build and baseline gate."""

TARGET_TOOLS = ("NashiRuntime", "ObjCRuntime", "CoreGraphics", "Foundation", "ImageIO", "CoreFoundation", "QuartzCore", "UIKit")
# Built in this order, AVFAudio before AVFoundation, which exports it.
TARGET_SWIFT_MODULES = ("Symbols", "CoreImage", "Combine", "CoreText", "SwiftUI", "SwiftData", "UserNotifications", "AVFAudio",
                        "AVFoundation", "Network", "Security", "CryptoKit", "DeviceCheck", "NashiHost")
# Those of them built before QuartzCore and UIKit, which may import them.
TARGET_UIKIT_IMPORTS = ("Symbols", "CoreImage")
TARGET_EXECUTABLES = ("nashi",)
