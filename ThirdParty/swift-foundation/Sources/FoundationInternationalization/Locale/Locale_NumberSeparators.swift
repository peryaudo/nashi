// SPDX-License-Identifier: Apache-2.0
// Simulator number separators for the toolchain's full default locale list.
// See docs/spec/Foundation/String.md, "Format symbols of each locale identifier".

import FoundationEssentials

package enum LocaleNumberSeparators {
    static let byIdentifier: [String: (grouping: String, decimal: String, primary: Int32?, secondary: Int32?)] =
        Dictionary(uniqueKeysWithValues: data.split(separator: "\n").map { row in
            let fields = row.split(separator: "|", omittingEmptySubsequences: false)
            return (String(fields[0]), (String(fields[1]), String(fields[2]), Int32(fields[3]), Int32(fields[4])))
        })

    package static func groupingSizes(for locale: Locale) -> (primary: Int32?, secondary: Int32?)? {
        let components = Locale.Components(identifier: locale.identifier)
        guard components.numberingSystem == nil else { return nil }
        let identifier = defaultIdentifier(locale.identifier, components: components)
        return byIdentifier[identifier].map { ($0.primary, $0.secondary) }
    }

    static func defaultIdentifier(_ identifier: String, components: Locale.Components) -> String {
        let base = String(identifier.prefix { $0 != "@" })
        if components.region == nil, byIdentifier[base] != nil {
            return base
        }

        let language = components.languageComponents
        let locale = Locale.Components(
            languageCode: language.languageCode, script: language.script,
            languageRegion: components.region ?? language.region
        )
        if let variant = components.variant {
            return locale.icuIdentifier + "_" + variant.identifier.uppercased()
        }
        return locale.icuIdentifier
    }

    // Identifier, grouping separator, radix, and the two group widths
    // visible from the right in the signed field. Empty widths are unobserved.
    private static let data = """
    af| |,|3|3
    af_NA| |,|3|3
    af_ZA| |,|3|3
    agq| |,|3|3
    agq_CM| |,|3|3
    ain|,|.|3|3
    ain_JP|,|.|3|3
    ak|,|.|3|3
    ak_GH|,|.|3|3
    am|,|.|3|3
    am_ET|,|.|3|3
    apw|,|.|3|3
    apw_US|,|.|3|3
    ar|,|.|3|3
    ar_001|,|.|3|3
    ar_AE|,|.|3|3
    ar_BH|٬|٫|3|3
    ar_DJ|٬|٫|3|3
    ar_DZ|.|,|3|3
    ar_EG|٬|٫|3|3
    ar_EH|,|.|3|3
    ar_ER|٬|٫|3|3
    ar_IL|٬|٫|3|3
    ar_IQ|٬|٫|3|3
    ar_JO|٬|٫|3|3
    ar_KM|٬|٫|3|3
    ar_KW|٬|٫|3|3
    ar_LB|٬|٫|3|3
    ar_LY|.|,|3|3
    ar_MA|.|,|3|3
    ar_MR|٬|٫|3|3
    ar_OM|٬|٫|3|3
    ar_PS|٬|٫|3|3
    ar_QA|٬|٫|3|3
    ar_SA|٬|٫|3|3
    ar_SD|٬|٫|3|3
    ar_SO|٬|٫|3|3
    ar_SS|٬|٫|3|3
    ar_SY|٬|٫|3|3
    ar_TD|٬|٫|3|3
    ar_TN|.|,|3|3
    ar_YE|٬|٫|3|3
    arn|,|.|3|3
    arn_CL|,|.|3|3
    as|,|.|3|2
    as_IN|,|.|3|2
    asa|,|.|3|3
    asa_TZ|,|.|3|3
    ast|.|,|3|3
    ast_ES|.|,|3|3
    az|.|,|3|3
    az_Cyrl|.|,|3|3
    az_Cyrl_AZ|.|,|3|3
    az_Latn|.|,|3|3
    az_Latn_AZ|.|,|3|3
    ba|,|.|3|3
    ba_RU|,|.|3|3
    bas| |,|3|3
    bas_CM| |,|3|3
    be| |,|3|3
    be_BY| |,|3|3
    bem|,|.|3|3
    bem_ZM|,|.|3|3
    ber|,|.|3|3
    ber_Latn|,|.|3|3
    ber_Latn_MA|,|.|3|3
    ber_Tfng|,|.|3|3
    ber_Tfng_MA|,|.|3|3
    bez|,|.|3|3
    bez_TZ|,|.|3|3
    bg| |,|3|3
    bg_BG| |,|3|3
    bgc|,|.|3|3
    bgc_IN|,|.|3|3
    bho|,|.|3|3
    bho_IN|,|.|3|3
    blo| |,|3|3
    blo_BJ| |,|3|3
    bm|,|.|3|3
    bm_ML|,|.|3|3
    bn|,|.|3|2
    bn_BD|,|.|3|2
    bn_IN|,|.|3|2
    bo|,|.|3|3
    bo_CN|,|.|3|3
    bo_IN|,|.|3|3
    br| |,|3|3
    br_FR| |,|3|3
    brx|,|.|3|2
    brx_IN|,|.|3|2
    bs|.|,|3|3
    bs_Cyrl|.|,|3|3
    bs_Cyrl_BA|.|,|3|3
    bs_Latn|.|,|3|3
    bs_Latn_BA|.|,|3|3
    byn|,|.|3|3
    byn_ER|,|.|3|3
    ca|.|,|3|3
    ca_AD|.|,|3|3
    ca_ES|.|,|3|3
    ca_FR|.|,|3|3
    ca_IT|.|,|3|3
    ccp|,|.|3|2
    ccp_BD|,|.|3|2
    ccp_IN|,|.|3|2
    ce|,|.|3|3
    ce_RU|,|.|3|3
    ceb|,|.|3|3
    ceb_PH|,|.|3|3
    cgg|,|.|3|3
    cgg_UG|,|.|3|3
    cho|,|.|3|3
    cho_US|,|.|3|3
    chr|,|.|3|3
    chr_US|,|.|3|3
    cic|,|.|3|3
    cic_US|,|.|3|3
    ckb|٬|٫|3|3
    ckb_IQ|٬|٫|3|3
    ckb_IR|٬|٫|3|3
    co|,|.|3|3
    co_FR|,|.|3|3
    cs| |,|3|3
    cs_CZ| |,|3|3
    csw|,|.|3|3
    csw_CA|,|.|3|3
    cv| |,|3|3
    cv_RU| |,|3|3
    cy|,|.|3|3
    cy_GB|,|.|3|3
    da|.|,|3|3
    da_DK|.|,|3|3
    da_GL|.|,|3|3
    dav|,|.|3|3
    dav_KE|,|.|3|3
    de|.|,|3|3
    de_AT|.|,|3|3
    de_BE|.|,|3|3
    de_CH|’|.|3|3
    de_DE|.|,|3|3
    de_IT|.|,|3|3
    de_LI|’|.|3|3
    de_LU|.|,|3|3
    dje| |.|3|3
    dje_NE| |.|3|3
    doi|,|.|3|3
    doi_IN|,|.|3|3
    dsb|.|,|3|3
    dsb_DE|.|,|3|3
    dua| |,|3|3
    dua_CM| |,|3|3
    dv|,|.|3|3
    dv_MV|,|.|3|3
    dyo| |,|3|3
    dyo_SN| |,|3|3
    dz|,|.|3|2
    dz_BT|,|.|3|2
    ebu|,|.|3|3
    ebu_KE|,|.|3|3
    ee|,|.|3|3
    ee_GH|,|.|3|3
    ee_TG|,|.|3|3
    el|.|,|3|3
    el_CY|.|,|3|3
    el_GR|.|,|3|3
    en|,|.|3|3
    en_001|,|.|3|3
    en_150|,|.|3|3
    en_AE|,|.|3|3
    en_AG|,|.|3|3
    en_AI|,|.|3|3
    en_AL| |,|3|3
    en_AR|.|,|3|3
    en_AS|,|.|3|3
    en_AT|.|,|3|3
    en_AU|,|.|3|3
    en_BB|,|.|3|3
    en_BD|,|.|3|2
    en_BE|.|,|3|3
    en_BG| |,|3|3
    en_BI|,|.|3|3
    en_BM|,|.|3|3
    en_BN|,|.|3|3
    en_BR|.|,|3|3
    en_BS|,|.|3|3
    en_BW|,|.|3|3
    en_BZ|,|.|3|3
    en_CA|,|.|3|3
    en_CC|,|.|3|3
    en_CH|'|.|3|3
    en_CK|,|.|3|3
    en_CL|.|,|3|3
    en_CM|,|.|3|3
    en_CN|,|.|3|3
    en_CO|.|,|3|3
    en_CV| |,|3|3
    en_CX|,|.|3|3
    en_CY|,|.|3|3
    en_CZ| |,|3|3
    en_DE|.|,|3|3
    en_DG|,|.|3|3
    en_DK|.|,|3|3
    en_DM|,|.|3|3
    en_EE| |,|3|3
    en_ER|,|.|3|3
    en_FI| |,|3|3
    en_FJ|,|.|3|3
    en_FK|,|.|3|3
    en_FM|,|.|3|3
    en_FR| |,|3|3
    en_GB|,|.|3|3
    en_GD|,|.|3|3
    en_GG|,|.|3|3
    en_GH|,|.|3|3
    en_GI|,|.|3|3
    en_GM|,|.|3|3
    en_GR|.|,|3|3
    en_GU|,|.|3|3
    en_GY|,|.|3|3
    en_HK|,|.|3|3
    en_HU| |,|3|3
    en_ID|.|,|3|3
    en_IE|,|.|3|3
    en_IL|,|.|3|3
    en_IM|,|.|3|3
    en_IN|,|.|3|2
    en_IO|,|.|3|3
    en_JE|,|.|3|3
    en_JM|,|.|3|3
    en_JP|,|.|3|3
    en_KE|,|.|3|3
    en_KI|,|.|3|3
    en_KN|,|.|3|3
    en_KR|,|.|3|3
    en_KY|,|.|3|3
    en_LC|,|.|3|3
    en_LR|,|.|3|3
    en_LS|,|.|3|3
    en_LT| |,|3|3
    en_LV| |,|3|3
    en_MG|,|.|3|3
    en_MH|,|.|3|3
    en_MM|,|.|3|3
    en_MO|,|.|3|3
    en_MP|,|.|3|3
    en_MS|,|.|3|3
    en_MT|,|.|3|3
    en_MU|,|.|3|3
    en_MV|,|.|3|3
    en_MW|,|.|3|3
    en_MX|,|.|3|3
    en_MY|,|.|3|3
    en_NA|,|.|3|3
    en_NF|,|.|3|3
    en_NG|,|.|3|3
    en_NL|.|,|3|3
    en_NO| |,|3|3
    en_NR|,|.|3|3
    en_NU|,|.|3|3
    en_NZ|,|.|3|3
    en_PG|,|.|3|3
    en_PH|,|.|3|3
    en_PK|,|.|3|3
    en_PL| |,|3|3
    en_PN|,|.|3|3
    en_PR|,|.|3|3
    en_PT| |,|3|3
    en_PW|,|.|3|3
    en_RU| |,|3|3
    en_RW|,|.|3|3
    en_SA|,|.|3|3
    en_SB|,|.|3|3
    en_SC|,|.|3|3
    en_SD|,|.|3|3
    en_SE| |,|3|3
    en_SG|,|.|3|3
    en_SH|,|.|3|3
    en_SI|.|,|3|3
    en_SK| |,|3|3
    en_SL|,|.|3|3
    en_SS|,|.|3|3
    en_SX|,|.|3|3
    en_SZ|,|.|3|3
    en_TC|,|.|3|3
    en_TH|,|.|3|3
    en_TK|,|.|3|3
    en_TO|,|.|3|3
    en_TR|.|,|3|3
    en_TT|,|.|3|3
    en_TV|,|.|3|3
    en_TW|,|.|3|3
    en_TZ|,|.|3|3
    en_UA| |,|3|3
    en_UG|,|.|3|3
    en_UM|,|.|3|3
    en_US|,|.|3|3
    en_US_POSIX|,|.||
    en_VC|,|.|3|3
    en_VG|,|.|3|3
    en_VI|,|.|3|3
    en_VU|,|.|3|3
    en_WS|,|.|3|3
    en_ZA| |,|3|3
    en_ZM|,|.|3|3
    en_ZW|,|.|3|3
    eo| |,|3|3
    eo_001| |,|3|3
    es|.|,|3|3
    es_003|.|,|3|3
    es_419|,|.|3|3
    es_AG|,|.|3|3
    es_AR|.|,|3|3
    es_BB|,|.|3|3
    es_BM|,|.|3|3
    es_BO|.|,|3|3
    es_BQ|.|,|3|3
    es_BR|,|.|3|3
    es_BS|,|.|3|3
    es_BZ|,|.|3|3
    es_CA|,|.|3|3
    es_CL|.|,|3|3
    es_CO|.|,|3|3
    es_CR|.|,|3|3
    es_CU|,|.|3|3
    es_CW|.|,|3|3
    es_DM|,|.|3|3
    es_DO|,|.|3|3
    es_EA|.|,|3|3
    es_EC|.|,|3|3
    es_ES|.|,|3|3
    es_GD|,|.|3|3
    es_GQ|.|,|3|3
    es_GT|,|.|3|3
    es_GY|,|.|3|3
    es_HN|,|.|3|3
    es_HT| |,|3|3
    es_IC|.|,|3|3
    es_KN|,|.|3|3
    es_KY|,|.|3|3
    es_LC|,|.|3|3
    es_MX|,|.|3|3
    es_NI|,|.|3|3
    es_PA|,|.|3|3
    es_PE|,|.|3|3
    es_PH|.|,|3|3
    es_PR|,|.|3|3
    es_PY|.|,|3|3
    es_SV|,|.|3|3
    es_TC|,|.|3|3
    es_TT|,|.|3|3
    es_US|,|.|3|3
    es_UY|.|,|3|3
    es_VC|,|.|3|3
    es_VE|.|,|3|3
    es_VG|,|.|3|3
    es_VI|,|.|3|3
    et| |,|3|3
    et_EE| |,|3|3
    eu|.|,|3|3
    eu_ES|.|,|3|3
    ewo| |,|3|3
    ewo_CM| |,|3|3
    fa|٬|٫|3|3
    fa_AF|٬|٫|3|3
    fa_IR|٬|٫|3|3
    ff| |,|3|3
    ff_Adlm|⹁|.|3|3
    ff_Adlm_BF|⹁|.|3|3
    ff_Adlm_CM|⹁|.|3|3
    ff_Adlm_GH|⹁|.|3|3
    ff_Adlm_GM|⹁|.|3|3
    ff_Adlm_GN|⹁|.|3|3
    ff_Adlm_GW|⹁|.|3|3
    ff_Adlm_LR|⹁|.|3|3
    ff_Adlm_MR|⹁|.|3|3
    ff_Adlm_NE|⹁|.|3|3
    ff_Adlm_NG|⹁|.|3|3
    ff_Adlm_SL|⹁|.|3|3
    ff_Adlm_SN|⹁|.|3|3
    ff_Latn| |,|3|3
    ff_Latn_BF| |,|3|3
    ff_Latn_CM| |,|3|3
    ff_Latn_GH|,|.|3|3
    ff_Latn_GM|,|.|3|3
    ff_Latn_GN| |,|3|3
    ff_Latn_GW| |,|3|3
    ff_Latn_LR|,|.|3|3
    ff_Latn_MR| |,|3|3
    ff_Latn_NE|,|.|3|3
    ff_Latn_NG|,|.|3|3
    ff_Latn_SL|,|.|3|3
    ff_Latn_SN| |,|3|3
    fi| |,|3|3
    fi_FI| |,|3|3
    fil|,|.|3|3
    fil_PH|,|.|3|3
    fo|.|,|3|3
    fo_DK|.|,|3|3
    fo_FO|.|,|3|3
    fr| |,|3|3
    fr_BE| |,|3|3
    fr_BF| |,|3|3
    fr_BI| |,|3|3
    fr_BJ| |,|3|3
    fr_BL| |,|3|3
    fr_CA| |,|3|3
    fr_CD| |,|3|3
    fr_CF| |,|3|3
    fr_CG| |,|3|3
    fr_CH|’|.|3|3
    fr_CI| |,|3|3
    fr_CM| |,|3|3
    fr_DJ| |,|3|3
    fr_DZ| |,|3|3
    fr_FR| |,|3|3
    fr_GA| |,|3|3
    fr_GF| |,|3|3
    fr_GN| |,|3|3
    fr_GP| |,|3|3
    fr_GQ| |,|3|3
    fr_HT| |,|3|3
    fr_KM| |,|3|3
    fr_LU|.|,|3|3
    fr_MA|.|,|3|3
    fr_MC| |,|3|3
    fr_MF| |,|3|3
    fr_MG| |,|3|3
    fr_ML| |,|3|3
    fr_MQ| |,|3|3
    fr_MR| |,|3|3
    fr_MU| |,|3|3
    fr_NC| |,|3|3
    fr_NE| |,|3|3
    fr_PF| |,|3|3
    fr_PM| |,|3|3
    fr_RE| |,|3|3
    fr_RW| |,|3|3
    fr_SC| |,|3|3
    fr_SN| |,|3|3
    fr_SY| |,|3|3
    fr_TD| |,|3|3
    fr_TG| |,|3|3
    fr_TN| |,|3|3
    fr_VU| |,|3|3
    fr_WF| |,|3|3
    fr_YT| |,|3|3
    fur|.|,|3|3
    fur_IT|.|,|3|3
    fy|.|,|3|3
    fy_NL|.|,|3|3
    ga|,|.|3|3
    ga_GB|,|.|3|3
    ga_IE|,|.|3|3
    gaa|,|.|3|3
    gaa_GH|,|.|3|3
    gd|,|.|3|3
    gd_GB|,|.|3|3
    gez|ወ|.|3|3
    gez_ER|ወ|.|3|3
    gez_ET|ወ|.|3|3
    gl|.|,|3|3
    gl_ES|.|,|3|3
    gn|,|.|3|3
    gn_PY|,|.|3|3
    gsw|’|.|3|3
    gsw_CH|’|.|3|3
    gsw_FR|’|.|3|3
    gsw_LI|’|.|3|3
    gu|,|.|3|2
    gu_IN|,|.|3|2
    guz|,|.|3|3
    guz_KE|,|.|3|3
    gv|,|.|3|3
    gv_IM|,|.|3|3
    ha|,|.|3|3
    ha_GH|,|.|3|3
    ha_NE|,|.|3|3
    ha_NG|,|.|3|3
    haw|,|.|3|3
    haw_US|,|.|3|3
    he|,|.|3|3
    he_IL|,|.|3|3
    hi|,|.|3|2
    hi_IN|,|.|3|2
    hi_Latn|,|.|3|2
    hi_Latn_IN|,|.|3|2
    hmn|,|.|3|3
    hmn_CN|,|.|3|3
    hr|.|,|3|3
    hr_BA|.|,|3|3
    hr_HR|.|,|3|3
    hsb|.|,|3|3
    hsb_DE|.|,|3|3
    hu| |,|3|3
    hu_HU| |,|3|3
    hy| |,|3|3
    hy_AM| |,|3|3
    ia|.|,|3|3
    ia_001|.|,|3|3
    id|.|,|3|3
    id_ID|.|,|3|3
    ie| |,|3|3
    ie_EE| |,|3|3
    ig|,|.|3|3
    ig_NG|,|.|3|3
    ii|,|.|3|3
    ii_CN|,|.|3|3
    inh|,|.|3|3
    io|,|.|3|3
    io_001|,|.|3|3
    is|.|,|3|3
    is_IS|.|,|3|3
    it|.|,|3|3
    it_CH|’|.|3|3
    it_IT|.|,|3|3
    it_SM|.|,|3|3
    it_VA|.|,|3|3
    iu|,|.|3|3
    iu_CA|,|.|3|3
    ja|,|.|3|3
    ja_JP|,|.|3|3
    jbo|,|.|3|3
    jbo_001|,|.|3|3
    jgo|.|,|3|3
    jgo_CM|.|,|3|3
    jmc|,|.|3|3
    jmc_TZ|,|.|3|3
    jv|.|,|3|3
    jv_ID|.|,|3|3
    ka| |,|3|3
    ka_GE| |,|3|3
    kab| |,|3|3
    kab_DZ| |,|3|3
    kaj|,|.|3|3
    kaj_NG|,|.|3|3
    kam|,|.|3|3
    kam_KE|,|.|3|3
    kcg|,|.|3|3
    kcg_NG|,|.|3|3
    kde|,|.|3|3
    kde_TZ|,|.|3|3
    kea| |,|3|3
    kea_CV| |,|3|3
    kgp|.|,|3|3
    kgp_BR|.|,|3|3
    khq| |.|3|3
    khq_ML| |.|3|3
    ki|,|.|3|3
    ki_KE|,|.|3|3
    kk| |,|3|3
    kk_Cyrl| |,|3|3
    kk_Cyrl_KZ| |,|3|3
    kk_KZ| |,|3|3
    kkj|.|,|3|3
    kkj_CM|.|,|3|3
    kl|.|,|3|3
    kl_GL|.|,|3|3
    kln|,|.|3|3
    kln_KE|,|.|3|3
    km|,|.|3|3
    km_KH|,|.|3|3
    kn|,|.|3|2
    kn_IN|,|.|3|2
    ko|,|.|3|3
    ko_CN|,|.|3|3
    ko_KP|,|.|3|3
    ko_KR|,|.|3|3
    kok|,|.|3|3
    kok_Deva|,|.|3|3
    kok_Deva_IN|,|.|3|2
    kok_Latn|,|.|3|2
    kok_Latn_IN|,|.|3|2
    kpe|,|.|3|3
    kpe_GN|,|.|3|3
    kpe_LR|,|.|3|3
    ks|٬|٫|3|3
    ks_Arab|٬|٫|3|3
    ks_Arab_IN|٬|٫|3|3
    ks_Aran_IN|٬|٫|3|3
    ks_Deva|,|.|3|3
    ks_Deva_IN|,|.|3|3
    ksb|,|.|3|3
    ksb_TZ|,|.|3|3
    ksf| |,|3|3
    ksf_CM| |,|3|3
    ksh| |,|3|3
    ksh_DE| |,|3|3
    ku|.|,|3|3
    ku_TR|.|,|3|3
    kw|,|.|3|3
    kw_GB|,|.|3|3
    kxv|,|.|3|2
    kxv_Deva|,|.|3|2
    kxv_Deva_IN|,|.|3|2
    kxv_Latn|,|.|3|2
    kxv_Latn_IN|,|.|3|2
    kxv_Orya|,|.|3|2
    kxv_Orya_IN|,|.|3|2
    kxv_Telu|,|.|3|2
    kxv_Telu_IN|,|.|3|2
    ky| |,|3|3
    ky_KG| |,|3|3
    lag|,|.|3|3
    lag_TZ|,|.|3|3
    lb|.|,|3|3
    lb_LU|.|,|3|3
    lg|,|.|3|3
    lg_UG|,|.|3|3
    lij|.|,|3|3
    lij_IT|.|,|3|3
    lkt|,|.|3|3
    lkt_US|,|.|3|3
    lmo|’|,|3|3
    lmo_IT|’|,|3|3
    ln|.|,|3|3
    ln_AO|.|,|3|3
    ln_CD|.|,|3|3
    ln_CF|.|,|3|3
    ln_CG|.|,|3|3
    lo|.|,|3|3
    lo_LA|.|,|3|3
    lrc|٬|٫|3|3
    lrc_IQ|٬|٫|3|3
    lrc_IR|٬|٫|3|3
    lt| |,|3|3
    lt_LT| |,|3|3
    lu|.|,|3|3
    lu_CD|.|,|3|3
    luo|,|.|3|3
    luo_KE|,|.|3|3
    lut|,|.|3|3
    luy|,|.|3|3
    luy_KE|,|.|3|3
    lv| |,|3|3
    lv_LV| |,|3|3
    mai|,|.|3|3
    mai_IN|,|.|3|3
    mas|,|.|3|3
    mas_KE|,|.|3|3
    mas_TZ|,|.|3|3
    mer|,|.|3|3
    mer_KE|,|.|3|3
    mfe| |.|3|3
    mfe_MU| |.|3|3
    mg|,|.|3|3
    mg_MG|,|.|3|3
    mgh|.|,|3|3
    mgh_MZ|.|,|3|3
    mgo|,|.|3|3
    mgo_CM|,|.|3|3
    mi|,|.|3|3
    mi_NZ|,|.|3|3
    mic|,|.|3|3
    mic_CA|,|.|3|3
    mid|,|.|3|3
    mid_IQ|,|.|3|3
    mk|.|,|3|3
    mk_MK|.|,|3|3
    ml|,|.|3|2
    ml_IN|,|.|3|2
    mn|,|.|3|3
    mn_MN|,|.|3|3
    mni|,|.|3|3
    mni_Beng|,|.|3|3
    mni_Beng_IN|,|.|3|3
    mni_Mtei|,|.|3|3
    mni_Mtei_IN|,|.|3|3
    moh|,|.|3|3
    moh_CA|,|.|3|3
    mr|,|.|3|2
    mr_IN|,|.|3|2
    ms|,|.|3|3
    ms_Arab|,|.|3|3
    ms_Arab_BN|.|,|3|3
    ms_Arab_MY|,|.|3|3
    ms_BN|.|,|3|3
    ms_ID|.|,|3|3
    ms_MY|,|.|3|3
    ms_SG|,|.|3|3
    mt|,|.|3|3
    mt_MT|,|.|3|3
    mua|.|,|3|3
    mua_CM|.|,|3|3
    mus|,|.|3|3
    mus_US|,|.|3|3
    my|,|.|3|3
    my_MM|,|.|3|3
    myv|,|.|3|3
    myv_RU|,|.|3|3
    mzn|٬|٫|3|3
    mzn_IR|٬|٫|3|3
    naq|,|.|3|3
    naq_NA|,|.|3|3
    nb| |,|3|3
    nb_NO| |,|3|3
    nb_SJ| |,|3|3
    nd|,|.|3|3
    nd_ZW|,|.|3|3
    nds|.|,|3|3
    nds_DE|.|,|3|3
    nds_NL|.|,|3|3
    ne|,|.|3|2
    ne_IN|,|.|3|2
    ne_NP|,|.|3|2
    nl|.|,|3|3
    nl_AW|.|,|3|3
    nl_BE|.|,|3|3
    nl_BQ|.|,|3|3
    nl_CW|.|,|3|3
    nl_NL|.|,|3|3
    nl_SR|.|,|3|3
    nl_SX|.|,|3|3
    nmg| |,|3|3
    nmg_CM| |,|3|3
    nn| |,|3|3
    nn_NO| |,|3|3
    nnh|.|,|3|3
    nnh_CM|.|,|3|3
    nnp|,|.|3|3
    nnp_IN|,|.|3|3
    no| |,|3|3
    nqo|،|.|3|3
    nqo_GN|،|.|3|3
    nr| |,|3|3
    nr_ZA| |,|3|3
    nso| |.|3|3
    nso_ZA| |.|3|3
    nus|,|.|3|3
    nus_SS|,|.|3|3
    nv|,|.|3|3
    nv_US|,|.|3|3
    ny|,|.|3|3
    ny_MW|,|.|3|3
    nyn|,|.|3|3
    nyn_UG|,|.|3|3
    oc| |,|3|3
    oc_ES| |,|3|3
    oc_FR| |,|3|3
    om|,|.|3|3
    om_ET|,|.|3|3
    om_KE|,|.|3|3
    or|,|.|3|2
    or_IN|,|.|3|2
    os| |,|3|3
    os_GE| |,|3|3
    os_RU| |,|3|3
    osa|,|.|3|3
    osa_US|,|.|3|3
    pa|,|.|3|2
    pa_Arab|٬|٫|3|3
    pa_Arab_PK|٬|٫|3|3
    pa_Aran_PK|٬|٫|3|3
    pa_Guru|,|.|3|2
    pa_Guru_IN|,|.|3|2
    pcm|,|.|3|3
    pcm_NG|,|.|3|3
    pl| |,|3|3
    pl_PL| |,|3|3
    pqm|,|.|3|3
    pqm_CA|,|.|3|3
    prg| |,|3|3
    prg_PL| |,|3|3
    ps|٬|٫|3|3
    ps_AF|٬|٫|3|3
    ps_PK|٬|٫|3|3
    pt|.|,|3|3
    pt_AO| |,|3|3
    pt_BR|.|,|3|3
    pt_CH| |,|3|3
    pt_CV| |,|3|3
    pt_FR| |,|3|3
    pt_GQ| |,|3|3
    pt_GW| |,|3|3
    pt_LU| |,|3|3
    pt_MO| |,|3|3
    pt_MZ| |,|3|3
    pt_PT| |,|3|3
    pt_ST| |,|3|3
    pt_TL| |,|3|3
    qu|,|.|3|3
    qu_BO|.|,|3|3
    qu_EC|,|.|3|3
    qu_PE|,|.|3|3
    raj|,|.|3|3
    raj_IN|,|.|3|3
    rej|,|.|3|3
    rej_ID|,|.|3|3
    rej_Rjng|,|.|3|3
    rej_Rjng_ID|,|.|3|3
    rhg|,|.|3|3
    rhg_Rohg|,|.|3|3
    rhg_Rohg_BD|,|.|3|3
    rhg_Rohg_MM|,|.|3|3
    rm|’|.|3|3
    rm_CH|’|.|3|3
    rn|.|,|3|3
    rn_BI|.|,|3|3
    ro|.|,|3|3
    ro_MD|.|,|3|3
    ro_RO|.|,|3|3
    rof|,|.|3|3
    rof_TZ|,|.|3|3
    ru| |,|3|3
    ru_BY| |,|3|3
    ru_KG| |,|3|3
    ru_KZ| |,|3|3
    ru_MD| |,|3|3
    ru_RU| |,|3|3
    ru_UA| |,|3|3
    rw|.|,|3|3
    rw_RW|.|,|3|3
    rwk|,|.|3|3
    rwk_TZ|,|.|3|3
    sa|,|.|3|2
    sa_IN|,|.|3|2
    sah| |,|3|3
    sah_RU| |,|3|3
    saq|,|.|3|3
    saq_KE|,|.|3|3
    sat|,|.|3|3
    sat_Deva|,|.|3|3
    sat_Deva_IN|,|.|3|3
    sat_Olck|,|.|3|3
    sat_Olck_IN|,|.|3|3
    sbp|,|.|3|3
    sbp_TZ|,|.|3|3
    sc|.|,|3|3
    sc_IT|.|,|3|3
    scn|,|.|3|3
    scn_IT|,|.|3|3
    sd|٬|.|3|3
    sd_Arab|٬|.|3|3
    sd_Arab_PK|٬|.|3|3
    sd_Deva|,|.|3|3
    sd_Deva_IN|,|.|3|3
    se| |,|3|3
    se_FI| |,|3|3
    se_NO| |,|3|3
    se_SE| |,|3|3
    seh|.|,|3|3
    seh_MZ|.|,|3|3
    ses| |.|3|3
    ses_ML| |.|3|3
    sg|.|,|3|3
    sg_CF|.|,|3|3
    shi| |,|3|3
    shi_Latn| |,|3|3
    shi_Latn_MA| |,|3|3
    shi_Tfng| |,|3|3
    shi_Tfng_MA| |,|3|3
    si|,|.|3|3
    si_LK|,|.|3|3
    sjd|,|.|3|3
    sje|,|.|3|3
    sju|,|.|3|3
    sk| |,|3|3
    sk_SK| |,|3|3
    sl|.|,|3|3
    sl_SI|.|,|3|3
    sm|,|.|3|3
    sm_AS|,|.|3|3
    sm_WS|,|.|3|3
    smn| |,|3|3
    smn_FI| |,|3|3
    sn|,|.|3|3
    sn_ZW|,|.|3|3
    so|,|.|3|3
    so_DJ|,|.|3|3
    so_ET|,|.|3|3
    so_KE|,|.|3|3
    so_SO|,|.|3|3
    sq| |,|3|3
    sq_AL| |,|3|3
    sq_MK| |,|3|3
    sq_XK| |,|3|3
    sr|.|,|3|3
    sr_Cyrl|.|,|3|3
    sr_Cyrl_BA|.|,|3|3
    sr_Cyrl_ME|.|,|3|3
    sr_Cyrl_RS|.|,|3|3
    sr_Cyrl_XK|.|,|3|3
    sr_Latn|.|,|3|3
    sr_Latn_BA|.|,|3|3
    sr_Latn_ME|.|,|3|3
    sr_Latn_RS|.|,|3|3
    sr_Latn_XK|.|,|3|3
    ss| |,|3|3
    ss_SZ| |,|3|3
    ss_ZA| |,|3|3
    st|,|.|3|3
    st_LS|,|.|3|3
    st_ZA|,|.|3|3
    su|.|,|3|3
    su_Latn|.|,|3|3
    su_Latn_ID|.|,|3|3
    sv| |,|3|3
    sv_AX| |,|3|3
    sv_FI| |,|3|3
    sv_SE| |,|3|3
    sw|,|.|3|3
    sw_CD|.|,|3|3
    sw_KE|,|.|3|3
    sw_TZ|,|.|3|3
    sw_UG|,|.|3|3
    syr|,|.|3|3
    syr_IQ|,|.|3|3
    syr_SY|,|.|3|3
    szl| |,|3|3
    szl_PL| |,|3|3
    ta|,|.|3|2
    ta_IN|,|.|3|2
    ta_LK|,|.|3|2
    ta_MY|,|.|3|3
    ta_SG|,|.|3|3
    te|,|.|3|2
    te_IN|,|.|3|2
    teo|,|.|3|3
    teo_KE|,|.|3|3
    teo_UG|,|.|3|3
    tg| |,|3|3
    tg_TJ| |,|3|3
    th|,|.|3|3
    th_TH|,|.|3|3
    ti|,|.|3|3
    ti_ER|,|.|3|3
    ti_ET|,|.|3|3
    tig|,|.|3|3
    tig_ER|,|.|3|3
    tk| |,|3|3
    tk_TM| |,|3|3
    tn|’|.|3|3
    tn_BW|’|.|3|3
    tn_ZA|’|.|3|3
    to|,|.|3|3
    to_TO|,|.|3|3
    tok| |,|2|2
    tok_001| |,|2|2
    tr|.|,|3|3
    tr_CY|.|,|3|3
    tr_TR|.|,|3|3
    trv|,|.|3|3
    trv_TW|,|.|3|3
    ts| |,|3|3
    ts_ZA| |,|3|3
    tt| |,|3|3
    tt_RU| |,|3|3
    twq| |.|3|3
    twq_NE| |.|3|3
    tzm| |,|3|3
    tzm_MA| |,|3|3
    ug|,|.|3|3
    ug_CN|,|.|3|3
    uk| |,|3|3
    uk_UA| |,|3|3
    ur|,|.|3|2
    ur_Arab|,|.|3|2
    ur_Arab_IN|,|.|3|2
    ur_Arab_PK|,|.|3|2
    ur_Aran_IN|,|.|3|2
    ur_Aran_PK|,|.|3|2
    uz| |,|3|3
    uz_Arab|٬|٫|3|3
    uz_Arab_AF|٬|٫|3|3
    uz_Cyrl| |,|3|3
    uz_Cyrl_UZ| |,|3|3
    uz_Latn| |,|3|3
    uz_Latn_UZ| |,|3|3
    vai|,|.|3|3
    vai_Latn|,|.|3|3
    vai_Latn_LR|,|.|3|3
    vai_Vaii|,|.|3|3
    vai_Vaii_LR|,|.|3|3
    ve| |,|3|3
    ve_ZA| |,|3|3
    vec| |,|3|3
    vec_IT| |,|3|3
    vi|.|,|3|3
    vi_VN|.|,|3|3
    vmw|.|,|3|3
    vmw_MZ|.|,|3|3
    vun|,|.|3|3
    vun_TZ|,|.|3|3
    wa|,|.|3|3
    wa_BE|,|.|3|3
    wae|’|,|3|3
    wae_CH|’|,|3|3
    wal|’|.|3|3
    wal_ET|’|.|3|3
    wo|.|,|3|3
    wo_SN|.|,|3|3
    xh| |.|3|3
    xh_ZA| |.|3|3
    xnr|,|.|3|2
    xnr_IN|,|.|3|2
    xog|,|.|3|3
    xog_UG|,|.|3|3
    yav| |,|3|3
    yav_CM| |,|3|3
    yi|,|.|3|3
    yi_UA|,|.|3|3
    yo|,|.|3|3
    yo_BJ|,|.|3|3
    yo_NG|,|.|3|3
    yrl|.|,|3|3
    yrl_BR|.|,|3|3
    yrl_CO|.|,|3|3
    yrl_VE|.|,|3|3
    yue|,|.|3|3
    yue_Hans|,|.|3|3
    yue_Hans_CN|,|.|3|3
    yue_Hant|,|.|3|3
    yue_Hant_CN|,|.|3|3
    yue_Hant_HK|,|.|3|3
    za|,|.|3|3
    za_CN|,|.|3|3
    zgh| |,|3|3
    zgh_MA| |,|3|3
    zh|,|.|3|3
    zh_Hans|,|.|3|3
    zh_Hans_CN|,|.|3|3
    zh_Hans_HK|,|.|3|3
    zh_Hans_JP|,|.|3|3
    zh_Hans_MO|,|.|3|3
    zh_Hans_MY|,|.|3|3
    zh_Hans_SG|,|.|3|3
    zh_Hant|,|.|3|3
    zh_Hant_CN|,|.|3|3
    zh_Hant_HK|,|.|3|3
    zh_Hant_JP|,|.|3|3
    zh_Hant_MO|,|.|3|3
    zh_Hant_MY|,|.|3|3
    zh_Hant_TW|,|.|3|3
    zu|,|.|3|3
    zu_ZA|,|.|3|3
    """
}
