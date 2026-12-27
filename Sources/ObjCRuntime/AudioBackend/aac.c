// SPDX-License-Identifier: Apache-2.0
#include "shim.h"

#include <string.h>
#include <libavcodec/avcodec.h>
#include <libavformat/avformat.h>
#include <libavutil/avutil.h>
#include <libswresample/swresample.h>

static int is_lgpl(const char *license) {
    return license && (!strcmp(license, "LGPL version 2.1 or later") ||
                       !strcmp(license, "LGPL version 3 or later"));
}

int nashi_audio_has_aac(void) {
    int codec = is_lgpl(avcodec_license());
    int format = is_lgpl(avformat_license());
    int util = is_lgpl(avutil_license());
    int resample = is_lgpl(swresample_license());
    return codec && format && util && resample;
}
