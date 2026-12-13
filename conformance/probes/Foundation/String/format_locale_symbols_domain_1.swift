// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 1 of 6 of one fixed identifier list: af through en_AR.
func probe_Foundation_String_format_locale_symbols_domain_1(_ r: Recorder) {
    let identifiers = """
        af af_NA af_ZA agq agq_CM ain ain_JP ak ak_GH am
        am_ET apw apw_US ar ar_001 ar_AE ar_BH ar_DJ ar_DZ ar_EG
        ar_EH ar_ER ar_IL ar_IQ ar_JO ar_KM ar_KW ar_LB ar_LY ar_MA
        ar_MR ar_OM ar_PS ar_QA ar_SA ar_SD ar_SO ar_SS ar_SY ar_TD
        ar_TN ar_YE arn arn_CL as as_IN asa asa_TZ ast ast_ES
        az az_Cyrl az_Cyrl_AZ az_Latn az_Latn_AZ ba ba_RU bas bas_CM be
        be_BY bem bem_ZM ber ber_Latn ber_Latn_MA ber_Tfng ber_Tfng_MA bez bez_TZ
        bg bg_BG bgc bgc_IN bho bho_IN blo blo_BJ bm bm_ML
        bn bn_BD bn_IN bo bo_CN bo_IN br br_FR brx brx_IN
        bs bs_Cyrl bs_Cyrl_BA bs_Latn bs_Latn_BA byn byn_ER ca ca_AD ca_ES
        ca_FR ca_IT ccp ccp_BD ccp_IN ce ce_RU ceb ceb_PH cgg
        cgg_UG cho cho_US chr chr_US cic cic_US ckb ckb_IQ ckb_IR
        co co_FR cs cs_CZ csw csw_CA cv cv_RU cy cy_GB
        da da_DK da_GL dav dav_KE de de_AT de_BE de_CH de_DE
        de_IT de_LI de_LU dje dje_NE doi doi_IN dsb dsb_DE dua
        dua_CM dv dv_MV dyo dyo_SN dz dz_BT ebu ebu_KE ee
        ee_GH ee_TG el el_CY el_GR en en_001 en_150 en_AE en_AG
        en_AI en_AL en_AR
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
