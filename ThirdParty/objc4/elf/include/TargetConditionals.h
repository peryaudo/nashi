/*
 * Copyright (c) 2026 the Nashi project.
 *
 * @APPLE_LICENSE_HEADER_START@
 * 
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apple Public Source License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://www.opensource.apple.com/apsl/ and read it before using this
 * file.
 * 
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 * 
 * @APPLE_LICENSE_HEADER_END@
 */

/* The platform conditions of the Nashi target (<arch>-nashi-linux-gnu), which
 * presents itself to source as the iOS simulator: part of the ELF port of
 * objc4, written for it; nothing here comes from an Apple SDK. */

#ifndef _NASHI_OBJC_TARGETCONDITIONALS_H_
#define _NASHI_OBJC_TARGETCONDITIONALS_H_

#define TARGET_OS_MAC               1
#define TARGET_OS_OSX               0
#define TARGET_OS_IPHONE            1
#define TARGET_OS_IOS               1
#define TARGET_OS_MACCATALYST       0
#define TARGET_OS_TV                0
#define TARGET_OS_WATCH             0
#define TARGET_OS_VISION            0
#define TARGET_OS_BRIDGE            0
#define TARGET_OS_DRIVERKIT         0
#define TARGET_OS_SIMULATOR         1
#define TARGET_OS_EMBEDDED          0
#define TARGET_OS_WIN32             0
#define TARGET_OS_WINDOWS           0
#define TARGET_OS_UNIX              0
#define TARGET_OS_LINUX             0
#define TARGET_IPHONE_SIMULATOR     1

#define TARGET_RT_LITTLE_ENDIAN     1
#define TARGET_RT_BIG_ENDIAN        0
#define TARGET_RT_64_BIT            1
#define TARGET_RT_MAC_CFM           0
#define TARGET_RT_MAC_MACHO         0

/* clang defines __arm64__ for Darwin triples only, and objc4 asks for it. */
#if defined(__aarch64__) && !defined(__arm64__)
#   define __arm64__                1
#endif

#if defined(__aarch64__)
#   define TARGET_CPU_ARM64         1
#   define TARGET_CPU_X86_64        0
#elif defined(__x86_64__)
#   define TARGET_CPU_ARM64         0
#   define TARGET_CPU_X86_64        1
#else
#   error the Nashi target is aarch64 or x86_64
#endif
#define TARGET_CPU_ARM              0
#define TARGET_CPU_X86              0

#endif
