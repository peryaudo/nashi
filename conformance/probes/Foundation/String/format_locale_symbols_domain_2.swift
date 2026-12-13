// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 2 of 6 of one fixed identifier list: en_AS through es_PR.
func probe_Foundation_String_format_locale_symbols_domain_2(_ r: Recorder) {
    let identifiers = """
        en_AS en_AT en_AU en_BB en_BD en_BE en_BG en_BI en_BM en_BN
        en_BR en_BS en_BW en_BZ en_CA en_CC en_CH en_CK en_CL en_CM
        en_CN en_CO en_CV en_CX en_CY en_CZ en_DE en_DG en_DK en_DM
        en_EE en_ER en_FI en_FJ en_FK en_FM en_FR en_GB en_GD en_GG
        en_GH en_GI en_GM en_GR en_GU en_GY en_HK en_HU en_ID en_IE
        en_IL en_IM en_IN en_IO en_JE en_JM en_JP en_KE en_KI en_KN
        en_KR en_KY en_LC en_LR en_LS en_LT en_LV en_MG en_MH en_MM
        en_MO en_MP en_MS en_MT en_MU en_MV en_MW en_MX en_MY en_NA
        en_NF en_NG en_NL en_NO en_NR en_NU en_NZ en_PG en_PH en_PK
        en_PL en_PN en_PR en_PT en_PW en_RU en_RW en_SA en_SB en_SC
        en_SD en_SE en_SG en_SH en_SI en_SK en_SL en_SS en_SX en_SZ
        en_TC en_TH en_TK en_TO en_TR en_TT en_TV en_TW en_TZ en_UA
        en_UG en_UM en_US en_US_POSIX en_VC en_VG en_VI en_VU en_WS en_ZA
        en_ZM en_ZW eo eo_001 es es_003 es_419 es_AG es_AR es_BB
        es_BM es_BO es_BQ es_BR es_BS es_BZ es_CA es_CL es_CO es_CR
        es_CU es_CW es_DM es_DO es_EA es_EC es_ES es_GD es_GQ es_GT
        es_GY es_HN es_HT es_IC es_KN es_KY es_LC es_MX es_NI es_PA
        es_PE es_PH es_PR
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
