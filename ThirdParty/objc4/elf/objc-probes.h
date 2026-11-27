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

/***********************************************************************
* objc-probes.h
* The probes the runtime calls, for a system without dtrace: none fires.
* On Darwin this header is generated from objc-probes.d at build time.
**********************************************************************/

#ifndef _OBJC_ELF_PROBES_H_
#define _OBJC_ELF_PROBES_H_

#define OBJC_RUNTIME_LOAD_IMAGE(...) do { } while (0)
#define OBJC_RUNTIME_LOAD_IMAGE_ENABLED() (false)
#define OBJC_RUNTIME_OBJC_EXCEPTION_THROW(...) do { } while (0)
#define OBJC_RUNTIME_OBJC_EXCEPTION_THROW_ENABLED() (false)
#define OBJC_RUNTIME_OBJC_EXCEPTION_RETHROW() do { } while (0)
#define OBJC_RUNTIME_OBJC_EXCEPTION_RETHROW_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_CLASSES_START() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_CLASSES_START_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_CLASSES_END() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_CLASSES_END_ENABLED() (false)
#define OBJC_RUNTIME_REMAP_CLASSES_START() do { } while (0)
#define OBJC_RUNTIME_REMAP_CLASSES_START_ENABLED() (false)
#define OBJC_RUNTIME_REMAP_CLASSES_END() do { } while (0)
#define OBJC_RUNTIME_REMAP_CLASSES_END_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_VTABLES_START() do { } while (0)
#define OBJC_RUNTIME_FIXUP_VTABLES_START_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_VTABLES_END() do { } while (0)
#define OBJC_RUNTIME_FIXUP_VTABLES_END_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_PROTOCOLS_START() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_PROTOCOLS_START_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_PROTOCOLS_END() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_PROTOCOLS_END_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_PROTOCOLS_START() do { } while (0)
#define OBJC_RUNTIME_FIXUP_PROTOCOLS_START_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_PROTOCOLS_END() do { } while (0)
#define OBJC_RUNTIME_FIXUP_PROTOCOLS_END_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_CATEGORIES_START() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_CATEGORIES_START_ENABLED() (false)
#define OBJC_RUNTIME_DISCOVER_CATEGORIES_END() do { } while (0)
#define OBJC_RUNTIME_DISCOVER_CATEGORIES_END_ENABLED() (false)
#define OBJC_RUNTIME_REALIZE_NON_LAZY_CLASSES_START() do { } while (0)
#define OBJC_RUNTIME_REALIZE_NON_LAZY_CLASSES_START_ENABLED() (false)
#define OBJC_RUNTIME_REALIZE_NON_LAZY_CLASSES_END() do { } while (0)
#define OBJC_RUNTIME_REALIZE_NON_LAZY_CLASSES_END_ENABLED() (false)
#define OBJC_RUNTIME_REALIZE_FUTURE_CLASSES_START() do { } while (0)
#define OBJC_RUNTIME_REALIZE_FUTURE_CLASSES_START_ENABLED() (false)
#define OBJC_RUNTIME_REALIZE_FUTURE_CLASSES_END() do { } while (0)
#define OBJC_RUNTIME_REALIZE_FUTURE_CLASSES_END_ENABLED() (false)
#define OBJC_RUNTIME_CACHE_MISS(...) do { } while (0)
#define OBJC_RUNTIME_CACHE_MISS_ENABLED() (false)
#define OBJC_RUNTIME_CACHE_FLUSH(...) do { } while (0)
#define OBJC_RUNTIME_CACHE_FLUSH_ENABLED() (false)
#define OBJC_RUNTIME_AUTORELEASE_POOL_PUSH(...) do { } while (0)
#define OBJC_RUNTIME_AUTORELEASE_POOL_PUSH_ENABLED() (false)
#define OBJC_RUNTIME_AUTORELEASE_POOL_POP(...) do { } while (0)
#define OBJC_RUNTIME_AUTORELEASE_POOL_POP_ENABLED() (false)
#define OBJC_RUNTIME_AUTORELEASE_POOL_GROW(...) do { } while (0)
#define OBJC_RUNTIME_AUTORELEASE_POOL_GROW_ENABLED() (false)
#define OBJC_RUNTIME_FIRST_TIME_START(...) do { } while (0)
#define OBJC_RUNTIME_FIRST_TIME_START_ENABLED() (false)
#define OBJC_RUNTIME_FIRST_TIME_END(...) do { } while (0)
#define OBJC_RUNTIME_FIRST_TIME_END_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_SELECTORS_START(...) do { } while (0)
#define OBJC_RUNTIME_FIXUP_SELECTORS_START_ENABLED() (false)
#define OBJC_RUNTIME_FIXUP_SELECTORS_END(...) do { } while (0)
#define OBJC_RUNTIME_FIXUP_SELECTORS_END_ENABLED() (false)

#endif
