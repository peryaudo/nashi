// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 5 of 6 of one fixed identifier list: naq_NA through sn.
func probe_Foundation_String_format_locale_symbols_domain_5(_ r: Recorder) {
    let identifiers = """
        naq_NA nb nb_NO nb_SJ nd nd_ZW nds nds_DE nds_NL ne
        ne_IN ne_NP nl nl_AW nl_BE nl_BQ nl_CW nl_NL nl_SR nl_SX
        nmg nmg_CM nn nn_NO nnh nnh_CM nnp nnp_IN no nqo
        nqo_GN nr nr_ZA nso nso_ZA nus nus_SS nv nv_US ny
        ny_MW nyn nyn_UG oc oc_ES oc_FR om om_ET om_KE or
        or_IN os os_GE os_RU osa osa_US pa pa_Arab pa_Arab_PK pa_Aran_PK
        pa_Guru pa_Guru_IN pcm pcm_NG pl pl_PL pqm pqm_CA prg prg_PL
        ps ps_AF ps_PK pt pt_AO pt_BR pt_CH pt_CV pt_FR pt_GQ
        pt_GW pt_LU pt_MO pt_MZ pt_PT pt_ST pt_TL qu qu_BO qu_EC
        qu_PE raj raj_IN rej rej_ID rej_Rjng rej_Rjng_ID rhg rhg_Rohg rhg_Rohg_BD
        rhg_Rohg_MM rm rm_CH rn rn_BI ro ro_MD ro_RO rof rof_TZ
        ru ru_BY ru_KG ru_KZ ru_MD ru_RU ru_UA rw rw_RW rwk
        rwk_TZ sa sa_IN sah sah_RU saq saq_KE sat sat_Deva sat_Deva_IN
        sat_Olck sat_Olck_IN sbp sbp_TZ sc sc_IT scn scn_IT sd sd_Arab
        sd_Arab_PK sd_Deva sd_Deva_IN se se_FI se_NO se_SE seh seh_MZ ses
        ses_ML sg sg_CF shi shi_Latn shi_Latn_MA shi_Tfng shi_Tfng_MA si si_LK
        sjd sje sju sk sk_SK sl sl_SI sm sm_AS sm_WS
        smn smn_FI sn
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
