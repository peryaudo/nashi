// SPDX-License-Identifier: Apache-2.0

// ASCII space compaction observed across the brief and short duration locale
// inventories. A region or script is listed when its policy differs from its
// parent. These masks apply to unit labels only, outside the formatted number.
internal enum DurationBriefSpacing {
    static func compacts(_ unit: DurationUnit, localeIdentifier: String) -> Bool? {
        var identifier = localeIdentifier.prefix(while: { $0 != "@" })
        while !identifier.isEmpty {
            if let units = compactUnits[identifier] {
                return units.contains(unit.flag)
            }
            guard let separator = identifier.lastIndex(of: "_") else { break }
            identifier = identifier[..<separator]
        }
        return nil
    }

    private static let compactUnits: [Substring: NSCalendar.Unit] = {
        let groups: [(units: NSCalendar.Unit, locales: String)] = [
            ([], """
            af agq ain ak am apw arn as asa az ba bas be bem ber bez bg bgc bho blo bm bn bo brx bs byn
            ccp ce cgg cho cic ckb co cs cst csw cv da dav dje doi dsb dua dv dyo dz ebu ee el eo es et
            eu ewo ff fi fr fur fy ga gez gl gn gsw gu guz gv haw hch he hi hmn hr hsb ht hu ie ig ii inh
            io isc it iu ja jbo jgo jmc kab kaj kam kcg kde kea kgp khq ki kk kkj kl kln km ko kpe ks ksb
            ksf kw kxv ky lag lb lg lij lkt lmo ln lo lrc lt lu luo lut luy lv mai mas mer mfe mg mgh mgo
            mi mic mid mk ml mni moh ms_Arab mt mua mus my myv mzn naq nb nd nds ne nez nl nmg nnh nnp no
            nr nso nus nv ny nyn oc om os osa pa pqm prg qu raj rej rhg rm rn rof ru rw rwk sa sah saq
            sat sbp scn sd_Deva seh ses sg shi shp si sjd sje sju sk sl sm smn sn sq sr ss st su sv sw
            syr szl ta teo tg tig tn to tok tr trv ts tt twq tzm ur uz vai ve vmw vun wa wae wal wo xh
            xnr xog yav yi yrl yue za zgh zh zu
            """),
            ([.minute], """
            id yo
            """),
            ([.weekOfMonth], """
            ceb ro
            """),
            ([.year], """
            is ti
            """),
            ([.day, .hour], """
            jv
            """),
            ([.day, .minute], """
            ps
            """),
            ([.month, .weekOfMonth], """
            nn
            """),
            ([.year, .month], """
            mn
            """),
            ([.year, .weekOfMonth], """
            ca
            """),
            ([.hour, .minute, .second], """
            fa ka pl pt ug
            """),
            ([.month, .hour, .minute], """
            hy
            """),
            ([.year, .month, .weekOfMonth], """
            uk
            """),
            ([.day, .hour, .minute, .second], """
            ksh
            """),
            ([.year, .month, .weekOfMonth, .day], """
            es_419 es_AG es_BB es_BM es_BO es_BQ es_BR es_BS es_BZ es_CA es_CL es_CR es_CU es_CW es_DM
            es_DO es_EC es_GD es_GT es_GY es_HN es_HT es_KN es_KY es_LC es_MX es_NI es_PA es_PE es_PR
            es_PY es_SV es_TC es_TT es_US es_UY es_VC es_VE es_VG es_VI
            """),
            ([.year, .weekOfMonth, .minute, .second], """
            fil
            """),
            ([.year, .day, .hour, .minute, .second], """
            ff_Adlm
            """),
            ([.year, .month, .weekOfMonth, .day, .hour], """
            ha
            """),
            ([.year, .month, .weekOfMonth, .day, .minute], """
            cy
            """),
            ([.year, .month, .weekOfMonth, .day, .second], """
            es_AR sd
            """),
            ([.year, .month, .day, .hour, .minute, .second], """
            nqo or
            """),
            ([.year, .month, .weekOfMonth, .day, .hour, .minute], """
            kn
            """),
            ([.year, .month, .weekOfMonth, .day, .hour, .second], """
            kok
            """),
            ([.year, .month, .weekOfMonth, .day, .minute, .second], """
            so
            """),
            ([.year, .weekOfMonth, .day, .hour, .minute, .second], """
            fr_CA
            """),
            ([.year, .month, .weekOfMonth, .day, .hour, .minute, .second], """
            ar ast br chr de en fo gaa gd hi_Latn ia kok_Latn ku mr ms pcm sc se te th tk vec vi
            """),
        ]
        return Dictionary(uniqueKeysWithValues: groups.flatMap { group in
            group.locales.split(whereSeparator: \.isWhitespace).map { ($0, group.units) }
        })
    }()
}
