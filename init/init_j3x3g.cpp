#include <sys/system_properties.h>
/*
   Copyright (c) 2013, The Linux Foundation. All rights reserved.
   Copyright (c) 2026, ReQo (SM-J320H / j3x3g)
   Redistribution and use in source and binary forms, with or without
   modification, are permitted provided that the following conditions are
   met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of The Linux Foundation nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.
   THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
   WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
   MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
   ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
   BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
   CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
   SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
   BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
   WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
   IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <stdlib.h>
#include <string.h>

#include "vendor_init.h"
#include "property_service.h"
#include <stdio.h>
#include <android-base/logging.h>
#include <android-base/properties.h>
#define _INIT_FMT_LOG(sev, fmt, ...) do { char _b[256]; snprintf(_b, sizeof(_b), fmt, ##__VA_ARGS__); LOG(sev) << _b; } while (0)
#ifndef ERROR
#define ERROR(fmt, ...) _INIT_FMT_LOG(ERROR, fmt, ##__VA_ARGS__)
#endif
#ifndef INFO
#define INFO(fmt, ...) _INIT_FMT_LOG(INFO, fmt, ##__VA_ARGS__)
#endif
#ifndef WARNING
#define WARNING(fmt, ...) _INIT_FMT_LOG(WARNING, fmt, ##__VA_ARGS__)
#endif

#include "util.h"

#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>

/* [A10-fix-libinit] Android 10 init API uyumluluk katmanı */
#include <android-base/properties.h>
using android::init::property_set;
using android::init::import_kernel_cmdline;
static inline std::string property_get(const std::string& key) {
    return android::base::GetProperty(key, "");
}
static inline int property_get(const char* key, char* value, const char* default_value = "") {
    std::string v = android::base::GetProperty(key, default_value ? default_value : "");
    strncpy(value, v.c_str(), PROP_VALUE_MAX - 1);
    value[PROP_VALUE_MAX - 1] = '\0';
    return static_cast<int>(strlen(value));
}

static void import_kernel_hwrev(const std::string& key, const std::string& value, bool for_emulator)
{
    (void)for_emulator;
    if (key.empty()) return;

    if (key == "hw_revision") {
        property_set("ro.revision", value.c_str());
    }
}

void property_override(char const prop[], char const value[])
{
    prop_info *pi;

    pi = (prop_info*) __system_property_find(prop);
    if (pi)
        __system_property_update(pi, value, strlen(value));
    else
        __system_property_add(prop, strlen(prop), value, strlen(value));
}

void vendor_load_properties()
{
    std::string platform = property_get("ro.board.platform");
    if (platform.empty() || platform != ANDROID_TARGET)
        return;

    import_kernel_cmdline(false, import_kernel_hwrev);
    std::string revision = property_get("ro.revision");
    if (revision.empty())
        property_set("ro.revision", "0");

    const char* simslot_count_path = "/proc/simslot_count";
    char simslot_count[2] = "\0";

    FILE* file = fopen(simslot_count_path, "r");
    if (file != NULL) {
        int c = fgetc(file);
        fclose(file);
        if (c == '1' || c == '2') {
            simslot_count[0] = static_cast<char>(c);
            simslot_count[1] = '\0';
            property_set("ro.multisim.simslotcount", simslot_count);
            property_set("ro.msms.phone_count", simslot_count);
            property_override("ro.modem.w.count", simslot_count);
            property_set("persist.msms.phone_count", simslot_count);
            if (simslot_count[0] == '2')
                property_set("persist.radio.multisim.config", "dsds");
            else
                property_set("persist.radio.multisim.config", "ssss");
        }
    }

    /* Enforce Galaxy J3 (2016) user-facing model & clean j3x3g device identity */
    property_override("ro.product.model", "Galaxy J3 (2016)");
    property_override("ro.product.system.model", "Galaxy J3 (2016)");
    property_override("ro.product.vendor.model", "Galaxy J3 (2016)");
    property_override("ro.product.device", "j3x3g");
    property_override("ro.product.name", "j3x3g");
    property_override("ro.build.product", "j3x3g");

    std::string bootloader = property_get("ro.bootloader");
    std::string device = property_get("ro.product.device");
    INFO("Found bootloader id %s setting build properties for %s device\n",
         bootloader.c_str(), device.c_str());
}
