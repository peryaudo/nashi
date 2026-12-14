// SPDX-License-Identifier: Apache-2.0
// Complete display-name data for the known identifiers in US and Canadian
// English. See docs/spec/Foundation/TimeZone.md (U10 and U49).
#if canImport(FoundationEssentials)
import FoundationEssentials
#endif

enum NashiTimeZoneNames {
    static func name(for identifier: String, style: TimeZone.NameStyle, locale: String) -> String? {
        let names: [String]?
        switch locale {
        case "en_US", "en_US_POSIX":
            names = englishUS[identifier]
        case "en_CA":
            names = englishCA[identifier] ?? englishUS[identifier]
        default:
            return nil
        }
        guard let names else { return nil }
        let index = names.indices.contains(style.rawValue) ? style.rawValue : TimeZone.NameStyle.standard.rawValue
        return names[index]
    }

    private static func parse(_ table: String) -> [String: [String]] {
        Dictionary(uniqueKeysWithValues: table.split(separator: "\n").map { row in
            let fields = row.split(separator: "\t", omittingEmptySubsequences: false)
            return (String(fields[0]), fields.dropFirst().map(String.init))
        })
    }

    private static let englishUS = parse("""
    Africa/Abidjan	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Accra	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Addis_Ababa	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Ethiopia Time
    Africa/Algiers	Central European Standard Time	GMT+1	Central European Summer Time	GMT+1	Central European Standard Time	Algeria Time
    Africa/Asmara	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Eritrea Time
    Africa/Bamako	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Bangui	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Central African Republic Time
    Africa/Banjul	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Bissau	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Blantyre	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Malawi Time
    Africa/Brazzaville	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Congo - Brazzaville Time
    Africa/Bujumbura	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Burundi Time
    Africa/Cairo	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Egypt Time
    Africa/Casablanca	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Morocco Time
    Africa/Ceuta	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Ceuta Time
    Africa/Conakry	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Dakar	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Dar_es_Salaam	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Tanzania Time
    Africa/Djibouti	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Djibouti Time
    Africa/Douala	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Cameroon Time
    Africa/El_Aaiun	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Western Sahara Time
    Africa/Freetown	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Gaborone	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Botswana Time
    Africa/Harare	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Zimbabwe Time
    Africa/Johannesburg	South Africa Standard Time	GMT+2	GMT+02:00	GMT+2	South Africa Standard Time	South Africa Time
    Africa/Juba	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	South Sudan Time
    Africa/Kampala	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Uganda Time
    Africa/Khartoum	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Sudan Time
    Africa/Kigali	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Rwanda Time
    Africa/Kinshasa	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Kinshasa Time
    Africa/Lagos	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Nigeria Time
    Africa/Libreville	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Gabon Time
    Africa/Lome	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Luanda	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Angola Time
    Africa/Lubumbashi	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Lubumbashi Time
    Africa/Lusaka	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Zambia Time
    Africa/Malabo	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Equatorial Guinea Time
    Africa/Maputo	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Mozambique Time
    Africa/Maseru	South Africa Standard Time	GMT+2	GMT+02:00	GMT+2	South Africa Standard Time	Lesotho Time
    Africa/Mbabane	South Africa Standard Time	GMT+2	GMT+02:00	GMT+2	South Africa Standard Time	Eswatini Time
    Africa/Mogadishu	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Somalia Time
    Africa/Monrovia	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Nairobi	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Kenya Time
    Africa/Ndjamena	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Chad Time
    Africa/Niamey	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Niger Time
    Africa/Nouakchott	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Ouagadougou	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Porto-Novo	West Africa Standard Time	GMT+1	West Africa Summer Time	GMT+1	West Africa Standard Time	Benin Time
    Africa/Sao_Tome	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Africa/Tripoli	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+2	Eastern European Standard Time	Libya Time
    Africa/Tunis	Central European Standard Time	GMT+1	Central European Summer Time	GMT+1	Central European Standard Time	Tunisia Time
    Africa/Windhoek	Central Africa Time	GMT+2	GMT+02:00	GMT+2	Central Africa Time	Namibia Time
    America/Adak	Hawaii-Aleutian Standard Time	HAST	Hawaii-Aleutian Daylight Time	HADT	Hawaii-Aleutian Time	HAT
    America/Anchorage	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/Anguilla	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Antigua	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Araguaina	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Araguaina Time
    America/Argentina/Buenos_Aires	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Buenos Aires Time
    America/Argentina/Catamarca	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Catamarca Time
    America/Argentina/Cordoba	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Cordoba Time
    America/Argentina/Jujuy	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Jujuy Time
    America/Argentina/La_Rioja	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	La Rioja Time
    America/Argentina/Mendoza	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Mendoza Time
    America/Argentina/Rio_Gallegos	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Rio Gallegos Time
    America/Argentina/Salta	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Salta Time
    America/Argentina/San_Juan	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	San Juan Time
    America/Argentina/San_Luis	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	San Luis Time
    America/Argentina/Tucuman	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Tucuman Time
    America/Argentina/Ushuaia	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	Ushuaia Time
    America/Aruba	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Asuncion	Paraguay Standard Time	GMT-3	Paraguay Summer Time	GMT-3	Paraguay Standard Time	Paraguay Time
    America/Atikokan	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Standard Time	EST
    America/Bahia	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Bahia Time
    America/Bahia_Banderas	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Barbados	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Belem	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Belem Time
    America/Belize	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Blanc-Sablon	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Boa_Vista	Amazon Standard Time	GMT-4	Amazon Summer Time	GMT-4	Amazon Standard Time	Boa Vista Time
    America/Bogota	Colombia Standard Time	GMT-5	Colombia Summer Time	GMT-5	Colombia Standard Time	Colombia Time
    America/Boise	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Cambridge_Bay	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Campo_Grande	Amazon Standard Time	GMT-4	Amazon Summer Time	GMT-4	Amazon Standard Time	Campo Grande Time
    America/Cancun	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Standard Time	EST
    America/Caracas	Venezuela Time	GMT-4	GMT-04:00	GMT-4	Venezuela Time	Venezuela Time
    America/Cayenne	French Guiana Time	GMT-3	GMT-03:00	GMT-3	French Guiana Time	French Guiana Time
    America/Cayman	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Standard Time	EST
    America/Chicago	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Chihuahua	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Ciudad_Juarez	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Costa_Rica	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Coyhaique	Chile Standard Time	GMT-4	Chile Summer Time	GMT-4	Chile Time	Coyhaique Time
    America/Creston	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Standard Time	MST
    America/Cuiaba	Amazon Standard Time	GMT-4	Amazon Summer Time	GMT-4	Amazon Standard Time	Cuiaba Time
    America/Curacao	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Danmarkshavn	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    America/Dawson	Yukon Time	GMT-7	GMT-07:00	GMT-7	Yukon Time	Dawson Time
    America/Dawson_Creek	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Standard Time	MST
    America/Denver	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Detroit	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Dominica	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Edmonton	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Canada)	MT (Canada)
    America/Eirunepe	Acre Standard Time	GMT-5	Acre Summer Time	GMT-5	Acre Standard Time	Eirunepe Time
    America/El_Salvador	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Fort_Nelson	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Standard Time	MST
    America/Fortaleza	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Fortaleza Time
    America/Glace_Bay	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    America/Godthab	Greenland Standard Time	GMT-2	Greenland Summer Time	GMT-1	Greenland Time	Nuuk Time
    America/Goose_Bay	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    America/Grand_Turk	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Grenada	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Guadeloupe	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Guatemala	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Guayaquil	Ecuador Time	GMT-5	GMT-05:00	GMT-5	Ecuador Time	Ecuador Time
    America/Guyana	Guyana Time	GMT-4	GMT-04:00	GMT-4	Guyana Time	Guyana Time
    America/Halifax	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    America/Havana	Cuba Standard Time	GMT-5	Cuba Daylight Time	GMT-4	Cuba Time	Cuba Time
    America/Hermosillo	Mexican Pacific Standard Time	GMT-7	Mexican Pacific Daylight Time	GMT-7	Mexican Pacific Standard Time	Hermosillo Time
    America/Indiana/Indianapolis	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Indiana/Knox	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Indiana/Marengo	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Indiana/Petersburg	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Indiana/Tell_City	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Indiana/Vevay	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Indiana/Vincennes	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Indiana/Winamac	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Inuvik	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Inuvik)	MT (Inuvik)
    America/Iqaluit	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Jamaica	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Standard Time	EST
    America/Juneau	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/Kentucky/Louisville	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Kentucky/Monticello	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Kralendijk	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/La_Paz	Bolivia Time	GMT-4	GMT-04:00	GMT-4	Bolivia Time	Bolivia Time
    America/Lima	Peru Standard Time	GMT-5	Peru Summer Time	GMT-5	Peru Standard Time	Peru Time
    America/Los_Angeles	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time	PT
    America/Lower_Princes	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Maceio	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Maceio Time
    America/Managua	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Manaus	Amazon Standard Time	GMT-4	Amazon Summer Time	GMT-4	Amazon Standard Time	Manaus Time
    America/Marigot	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Martinique	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Matamoros	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Mazatlan	Mexican Pacific Standard Time	GMT-7	Mexican Pacific Daylight Time	GMT-7	Mexican Pacific Standard Time	Mazatlan Time
    America/Menominee	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Merida	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Metlakatla	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/Mexico_City	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Miquelon	St. Pierre & Miquelon Standard Time	GMT-3	St. Pierre & Miquelon Daylight Time	GMT-2	St. Pierre & Miquelon Time	St. Pierre & Miquelon Time
    America/Moncton	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    America/Monterrey	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Montevideo	Uruguay Standard Time	GMT-3	Uruguay Summer Time	GMT-3	Uruguay Standard Time	Uruguay Time
    America/Montreal	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Montserrat	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Nassau	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/New_York	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Nipigon	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Nome	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/Noronha	Fernando de Noronha Standard Time	GMT-2	Fernando de Noronha Summer Time	GMT-2	Fernando de Noronha Standard Time	Noronha Time
    America/North_Dakota/Beulah	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/North_Dakota/Center	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/North_Dakota/New_Salem	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Nuuk	Greenland Standard Time	GMT-2	Greenland Summer Time	GMT-1	Greenland Time	Nuuk Time
    America/Ojinaga	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Panama	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Standard Time	EST
    America/Pangnirtung	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Paramaribo	Suriname Time	GMT-3	GMT-03:00	GMT-3	Suriname Time	Suriname Time
    America/Phoenix	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Standard Time	MST
    America/Port-au-Prince	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Port_of_Spain	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Porto_Velho	Amazon Standard Time	GMT-4	Amazon Summer Time	GMT-4	Amazon Standard Time	Porto Velho Time
    America/Puerto_Rico	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Punta_Arenas	Chile Standard Time	GMT-4	Chile Summer Time	GMT-4	Chile Time	Punta Arenas Time
    America/Rainy_River	Central Standard Time	CST	Central Daylight Time	CDT	Central Time (Canada)	CT (Canada)
    America/Rankin_Inlet	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Recife	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Recife Time
    America/Regina	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Resolute	Central Standard Time	CST	Central Daylight Time	CDT	Central Time	CT
    America/Rio_Branco	Acre Standard Time	GMT-5	Acre Summer Time	GMT-5	Acre Standard Time	Rio Branco Time
    America/Santa_Isabel	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time	PT
    America/Santarem	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Santarem Time
    America/Santiago	Chile Standard Time	GMT-4	Chile Summer Time	GMT-3	Chile Time	Chile Time
    America/Santo_Domingo	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Sao_Paulo	Brasilia Standard Time	GMT-3	Brasilia Summer Time	GMT-3	Brasilia Standard Time	Sao Paulo Time
    America/Scoresbysund	Greenland Standard Time	GMT-2	Greenland Summer Time	GMT-1	Greenland Time	Ittoqqortoormiit Time
    America/Shiprock	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Sitka	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/St_Barthelemy	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/St_Johns	Newfoundland Standard Time	GMT-3:30	Newfoundland Daylight Time	GMT-2:30	Newfoundland Time	St. John’s Time
    America/St_Kitts	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/St_Lucia	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/St_Thomas	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/St_Vincent	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Swift_Current	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Tegucigalpa	Central Standard Time	CST	Central Daylight Time	CDT	Central Standard Time	CST
    America/Thule	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    America/Thunder_Bay	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Tijuana	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time	PT
    America/Toronto	Eastern Standard Time	EST	Eastern Daylight Time	EDT	Eastern Time	ET
    America/Tortola	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Standard Time	AST
    America/Vancouver	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time (Canada)	PT (Canada)
    America/Whitehorse	Yukon Time	GMT-7	GMT-07:00	GMT-7	Yukon Time	Whitehorse Time
    America/Winnipeg	Central Standard Time	CST	Central Daylight Time	CDT	Central Time (Canada)	CT (Canada)
    America/Yakutat	Alaska Standard Time	AKST	Alaska Daylight Time	AKDT	Alaska Time	AKT
    America/Yellowknife	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Canada)	MT (Canada)
    Antarctica/Casey	Australian Western Standard Time	GMT+8	Australian Western Daylight Time	GMT+8	Australian Western Standard Time	Casey Time
    Antarctica/Davis	Davis Time	GMT+7	GMT+07:00	GMT+7	Davis Time	Davis Time
    Antarctica/DumontDUrville	Dumont-d’Urville Time	GMT+10	GMT+10:00	GMT+10	Dumont-d’Urville Time	Dumont d’Urville Time
    Antarctica/Macquarie	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+11	Eastern Australia Time	Macquarie Time
    Antarctica/Mawson	Mawson Time	GMT+5	GMT+05:00	GMT+5	Mawson Time	Mawson Time
    Antarctica/McMurdo	New Zealand Standard Time	GMT+12	New Zealand Daylight Time	GMT+13	New Zealand Time	McMurdo Time
    Antarctica/Palmer	GMT-03:00	GMT-3	GMT-03:00	GMT-3	Palmer Time	Palmer Time
    Antarctica/Rothera	Rothera Time	GMT-3	GMT-03:00	GMT-3	Rothera Time	Rothera Time
    Antarctica/South_Pole	New Zealand Standard Time	GMT+12	New Zealand Daylight Time	GMT+13	New Zealand Time	McMurdo Time
    Antarctica/Syowa	Syowa Time	GMT+3	GMT+03:00	GMT+3	Syowa Time	Syowa Time
    Antarctica/Troll	Greenwich Mean Time	GMT	GMT+02:00	GMT+2	Troll Time	Troll Time
    Antarctica/Vostok	Vostok Time	GMT+5	GMT+05:00	GMT+5	Vostok Time	Vostok Time
    Arctic/Longyearbyen	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Svalbard & Jan Mayen Time
    Asia/Aden	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Yemen Time
    Asia/Almaty	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Almaty Time
    Asia/Amman	GMT+03:00	GMT+3	GMT+03:00	GMT+3	Jordan Time	Jordan Time
    Asia/Anadyr	Petropavlovsk-Kamchatski Standard Time	GMT+12	Petropavlovsk-Kamchatski Summer Time	GMT+12	Petropavlovsk-Kamchatski Standard Time	Anadyr Time
    Asia/Aqtau	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Aqtau Time
    Asia/Aqtobe	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Aqtobe Time
    Asia/Ashgabat	Turkmenistan Standard Time	GMT+5	Turkmenistan Summer Time	GMT+5	Turkmenistan Standard Time	Turkmenistan Time
    Asia/Atyrau	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Atyrau Time
    Asia/Baghdad	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Iraq Time
    Asia/Bahrain	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Bahrain Time
    Asia/Baku	Azerbaijan Standard Time	GMT+4	Azerbaijan Summer Time	GMT+4	Azerbaijan Standard Time	Azerbaijan Time
    Asia/Bangkok	Indochina Time	GMT+7	GMT+07:00	GMT+7	Indochina Time	Thailand Time
    Asia/Barnaul	Krasnoyarsk Standard Time	GMT+7	Krasnoyarsk Summer Time	GMT+7	Krasnoyarsk Standard Time	Barnaul Time
    Asia/Beirut	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Lebanon Time
    Asia/Bishkek	Kyrgyzstan Time	GMT+6	GMT+06:00	GMT+6	Kyrgyzstan Time	Kyrgyzstan Time
    Asia/Brunei	Brunei Darussalam Time	GMT+8	GMT+08:00	GMT+8	Brunei Darussalam Time	Brunei Time
    Asia/Calcutta	India Standard Time	GMT+5:30	GMT+05:30	GMT+5:30	India Standard Time	India Time
    Asia/Chita	Yakutsk Standard Time	GMT+9	Yakutsk Summer Time	GMT+9	Yakutsk Standard Time	Chita Time
    Asia/Choibalsan	Ulaanbaatar Standard Time	GMT+8	Ulaanbaatar Summer Time	GMT+8	Ulaanbaatar Standard Time	Ulaanbaatar Time
    Asia/Chongqing	China Standard Time	GMT+8	China Daylight Time	GMT+8	China Standard Time	China mainland Time
    Asia/Colombo	India Standard Time	GMT+5:30	GMT+05:30	GMT+5:30	India Standard Time	Sri Lanka Time
    Asia/Damascus	GMT+03:00	GMT+3	GMT+03:00	GMT+3	Syria Time	Syria Time
    Asia/Dhaka	Bangladesh Standard Time	GMT+6	Bangladesh Summer Time	GMT+6	Bangladesh Standard Time	Bangladesh Time
    Asia/Dili	East Timor Time	GMT+9	GMT+09:00	GMT+9	East Timor Time	Timor-Leste Time
    Asia/Dubai	Gulf Standard Time	GMT+4	GMT+04:00	GMT+4	Gulf Standard Time	United Arab Emirates Time
    Asia/Dushanbe	Tajikistan Time	GMT+5	GMT+05:00	GMT+5	Tajikistan Time	Tajikistan Time
    Asia/Famagusta	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Famagusta Time
    Asia/Gaza	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Gaza Time
    Asia/Harbin	China Standard Time	GMT+8	China Daylight Time	GMT+8	China Standard Time	China mainland Time
    Asia/Hebron	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Hebron Time
    Asia/Ho_Chi_Minh	Indochina Time	GMT+7	GMT+07:00	GMT+7	Indochina Time	Vietnam Time
    Asia/Hong_Kong	Hong Kong Standard Time	GMT+8	Hong Kong Summer Time	GMT+8	Hong Kong Standard Time	Hong Kong Time
    Asia/Hovd	Hovd Standard Time	GMT+7	Hovd Summer Time	GMT+7	Hovd Standard Time	Hovd Time
    Asia/Irkutsk	Irkutsk Standard Time	GMT+8	Irkutsk Summer Time	GMT+8	Irkutsk Standard Time	Irkutsk Time
    Asia/Jakarta	Western Indonesia Time	GMT+7	GMT+07:00	GMT+7	Western Indonesia Time	Jakarta Time
    Asia/Jayapura	Eastern Indonesia Time	GMT+9	GMT+09:00	GMT+9	Eastern Indonesia Time	Jayapura Time
    Asia/Jerusalem	Israel Standard Time	GMT+2	Israel Daylight Time	GMT+3	Israel Time	Israel Time
    Asia/Kabul	Afghanistan Time	GMT+4:30	GMT+04:30	GMT+4:30	Afghanistan Time	Afghanistan Time
    Asia/Kamchatka	Petropavlovsk-Kamchatski Standard Time	GMT+12	Petropavlovsk-Kamchatski Summer Time	GMT+12	Petropavlovsk-Kamchatski Standard Time	Kamchatka Time
    Asia/Karachi	Pakistan Standard Time	GMT+5	Pakistan Summer Time	GMT+5	Pakistan Standard Time	Pakistan Time
    Asia/Kashgar	GMT+06:00	GMT+6	GMT+06:00	GMT+6	Urumqi Time	Urumqi Time
    Asia/Kathmandu	Nepal Time	GMT+5:45	GMT+05:45	GMT+5:45	Nepal Time	Nepal Time
    Asia/Katmandu	Nepal Time	GMT+5:45	GMT+05:45	GMT+5:45	Nepal Time	Nepal Time
    Asia/Khandyga	Yakutsk Standard Time	GMT+9	Yakutsk Summer Time	GMT+9	Yakutsk Standard Time	Khandyga Time
    Asia/Krasnoyarsk	Krasnoyarsk Standard Time	GMT+7	Krasnoyarsk Summer Time	GMT+7	Krasnoyarsk Standard Time	Krasnoyarsk Time
    Asia/Kuala_Lumpur	Malaysia Time	GMT+8	GMT+08:00	GMT+8	Malaysia Time	Malaysia Time
    Asia/Kuching	Malaysia Time	GMT+8	GMT+08:00	GMT+8	Malaysia Time	Kuching Time
    Asia/Kuwait	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Kuwait Time
    Asia/Macau	China Standard Time	GMT+8	China Daylight Time	GMT+8	China Standard Time	Macao Time
    Asia/Magadan	Magadan Standard Time	GMT+11	Magadan Summer Time	GMT+11	Magadan Standard Time	Magadan Time
    Asia/Makassar	Central Indonesia Time	GMT+8	GMT+08:00	GMT+8	Central Indonesia Time	Makassar Time
    Asia/Manila	Philippine Standard Time	GMT+8	Philippine Summer Time	GMT+8	Philippine Standard Time	Philippines Time
    Asia/Muscat	Gulf Standard Time	GMT+4	GMT+04:00	GMT+4	Gulf Standard Time	Oman Time
    Asia/Nicosia	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Nicosia Time
    Asia/Novokuznetsk	Krasnoyarsk Standard Time	GMT+7	Krasnoyarsk Summer Time	GMT+7	Krasnoyarsk Standard Time	Novokuznetsk Time
    Asia/Novosibirsk	Krasnoyarsk Standard Time	GMT+7	Krasnoyarsk Summer Time	GMT+7	Krasnoyarsk Standard Time	Novosibirsk Time
    Asia/Omsk	Omsk Standard Time	GMT+6	Omsk Summer Time	GMT+6	Omsk Standard Time	Omsk Time
    Asia/Oral	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Oral Time
    Asia/Phnom_Penh	Indochina Time	GMT+7	GMT+07:00	GMT+7	Indochina Time	Cambodia Time
    Asia/Pontianak	Western Indonesia Time	GMT+7	GMT+07:00	GMT+7	Western Indonesia Time	Pontianak Time
    Asia/Pyongyang	Korean Standard Time	GMT+9	Korean Daylight Time	GMT+9	Korean Standard Time	North Korea Time
    Asia/Qatar	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Qatar Time
    Asia/Qostanay	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Kostanay Time
    Asia/Qyzylorda	Kazakhstan Time	GMT+5	GMT+05:00	GMT+5	Kazakhstan Time	Qyzylorda Time
    Asia/Rangoon	Myanmar Time	GMT+6:30	GMT+06:30	GMT+6:30	Myanmar Time	Myanmar (Burma) Time
    Asia/Riyadh	Arabian Standard Time	GMT+3	Arabian Daylight Time	GMT+3	Arabian Standard Time	Saudi Arabia Time
    Asia/Sakhalin	Magadan Standard Time	GMT+11	Magadan Summer Time	GMT+11	Magadan Standard Time	Sakhalin Time
    Asia/Samarkand	Uzbekistan Standard Time	GMT+5	Uzbekistan Summer Time	GMT+5	Uzbekistan Standard Time	Samarkand Time
    Asia/Seoul	Korean Standard Time	GMT+9	Korean Daylight Time	GMT+9	Korean Standard Time	South Korea Time
    Asia/Shanghai	China Standard Time	GMT+8	China Daylight Time	GMT+8	China Standard Time	China mainland Time
    Asia/Singapore	Singapore Standard Time	GMT+8	GMT+08:00	GMT+8	Singapore Standard Time	Singapore Time
    Asia/Srednekolymsk	Magadan Standard Time	GMT+11	Magadan Summer Time	GMT+11	Magadan Standard Time	Srednekolymsk Time
    Asia/Taipei	Taipei Standard Time	GMT+8	Taipei Daylight Time	GMT+8	Taipei Standard Time	Taiwan Time
    Asia/Tashkent	Uzbekistan Standard Time	GMT+5	Uzbekistan Summer Time	GMT+5	Uzbekistan Standard Time	Uzbekistan Time
    Asia/Tbilisi	Georgia Standard Time	GMT+4	Georgia Summer Time	GMT+4	Georgia Standard Time	Georgia Time
    Asia/Tehran	Iran Standard Time	GMT+3:30	Iran Daylight Time	GMT+3:30	Iran Standard Time	Iran Time
    Asia/Thimphu	Bhutan Time	GMT+6	GMT+06:00	GMT+6	Bhutan Time	Bhutan Time
    Asia/Tokyo	Japan Standard Time	GMT+9	Japan Daylight Time	GMT+9	Japan Standard Time	Japan Time
    Asia/Tomsk	Krasnoyarsk Standard Time	GMT+7	Krasnoyarsk Summer Time	GMT+7	Krasnoyarsk Standard Time	Tomsk Time
    Asia/Ulaanbaatar	Ulaanbaatar Standard Time	GMT+8	Ulaanbaatar Summer Time	GMT+8	Ulaanbaatar Standard Time	Ulaanbaatar Time
    Asia/Urumqi	GMT+06:00	GMT+6	GMT+06:00	GMT+6	Urumqi Time	Urumqi Time
    Asia/Ust-Nera	Vladivostok Standard Time	GMT+10	Vladivostok Summer Time	GMT+10	Vladivostok Standard Time	Ust-Nera Time
    Asia/Vientiane	Indochina Time	GMT+7	GMT+07:00	GMT+7	Indochina Time	Laos Time
    Asia/Vladivostok	Vladivostok Standard Time	GMT+10	Vladivostok Summer Time	GMT+10	Vladivostok Standard Time	Vladivostok Time
    Asia/Yakutsk	Yakutsk Standard Time	GMT+9	Yakutsk Summer Time	GMT+9	Yakutsk Standard Time	Yakutsk Time
    Asia/Yangon	Myanmar Time	GMT+6:30	GMT+06:30	GMT+6:30	Myanmar Time	Myanmar (Burma) Time
    Asia/Yekaterinburg	Yekaterinburg Standard Time	GMT+5	Yekaterinburg Summer Time	GMT+5	Yekaterinburg Standard Time	Yekaterinburg Time
    Asia/Yerevan	Armenia Standard Time	GMT+4	Armenia Summer Time	GMT+4	Armenia Standard Time	Armenia Time
    Atlantic/Azores	Azores Standard Time	GMT-1	Azores Summer Time	GMT	Azores Time	Azores Time
    Atlantic/Bermuda	Atlantic Standard Time	AST	Atlantic Daylight Time	ADT	Atlantic Time	AT
    Atlantic/Canary	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Canary Time
    Atlantic/Cape_Verde	Cape Verde Standard Time	GMT-1	Cape Verde Summer Time	GMT-1	Cape Verde Standard Time	Cape Verde Time
    Atlantic/Faroe	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Faroe Islands Time
    Atlantic/Madeira	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Madeira Time
    Atlantic/Reykjavik	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Atlantic/South_Georgia	South Georgia Time	GMT-2	GMT-02:00	GMT-2	South Georgia Time	So. Georgia & So. Sandwich Isl. Time
    Atlantic/St_Helena	Greenwich Mean Time	GMT	GMT	GMT	Greenwich Mean Time	GMT
    Atlantic/Stanley	Falkland Islands Standard Time	GMT-3	Falkland Islands Summer Time	GMT-3	Falkland Islands Standard Time	Falkland Islands Time
    Australia/Adelaide	Australian Central Standard Time	GMT+9:30	Australian Central Daylight Time	GMT+10:30	Central Australia Time	Adelaide Time
    Australia/Brisbane	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+10	Australian Eastern Standard Time	Brisbane Time
    Australia/Broken_Hill	Australian Central Standard Time	GMT+9:30	Australian Central Daylight Time	GMT+10:30	Central Australia Time	Broken Hill Time
    Australia/Currie	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+11	Eastern Australia Time	Hobart Time
    Australia/Darwin	Australian Central Standard Time	GMT+9:30	Australian Central Daylight Time	GMT+9:30	Australian Central Standard Time	Darwin Time
    Australia/Eucla	Australian Central Western Standard Time	GMT+8:45	Australian Central Western Daylight Time	GMT+8:45	Australian Central Western Standard Time	Eucla Time
    Australia/Hobart	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+11	Eastern Australia Time	Hobart Time
    Australia/Lindeman	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+10	Australian Eastern Standard Time	Lindeman Time
    Australia/Lord_Howe	Lord Howe Standard Time	GMT+10:30	Lord Howe Daylight Time	GMT+11	Lord Howe Time	Lord Howe Time
    Australia/Melbourne	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+11	Eastern Australia Time	Melbourne Time
    Australia/Perth	Australian Western Standard Time	GMT+8	Australian Western Daylight Time	GMT+8	Australian Western Standard Time	Perth Time
    Australia/Sydney	Australian Eastern Standard Time	GMT+10	Australian Eastern Daylight Time	GMT+11	Eastern Australia Time	Sydney Time
    Europe/Amsterdam	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Netherlands Time
    Europe/Andorra	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Andorra Time
    Europe/Astrakhan	Samara Standard Time	GMT+4	Samara Summer Time	GMT+4	Samara Standard Time	Astrakhan Time
    Europe/Athens	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Greece Time
    Europe/Belgrade	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Serbia Time
    Europe/Berlin	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Germany Time
    Europe/Bratislava	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Slovakia Time
    Europe/Brussels	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Belgium Time
    Europe/Bucharest	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Romania Time
    Europe/Budapest	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Hungary Time
    Europe/Busingen	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Busingen Time
    Europe/Chisinau	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Moldova Time
    Europe/Copenhagen	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Denmark Time
    Europe/Dublin	GMT	GMT	Irish Standard Time	GMT+1	Ireland Time	Ireland Time
    Europe/Gibraltar	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Gibraltar Time
    Europe/Guernsey	GMT	GMT	GMT+01:00	GMT+1	Guernsey Time	Guernsey Time
    Europe/Helsinki	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Finland Time
    Europe/Isle_of_Man	GMT	GMT	GMT+01:00	GMT+1	Isle of Man Time	Isle of Man Time
    Europe/Istanbul	GMT+03:00	GMT+3	GMT+03:00	GMT+3	Türkiye Time	Türkiye Time
    Europe/Jersey	GMT	GMT	GMT+01:00	GMT+1	Jersey Time	Jersey Time
    Europe/Kaliningrad	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+2	Eastern European Standard Time	Kaliningrad Time
    Europe/Kiev	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Ukraine Time
    Europe/Kirov	Moscow Standard Time	GMT+3	Moscow Summer Time	GMT+3	Moscow Standard Time	Kirov Time
    Europe/Kyiv	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Ukraine Time
    Europe/Lisbon	Western European Standard Time	GMT	Western European Summer Time	GMT+1	Western European Time	Portugal Time
    Europe/Ljubljana	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Slovenia Time
    Europe/London	GMT	GMT	British Summer Time	GMT+1	United Kingdom Time	United Kingdom Time
    Europe/Luxembourg	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Luxembourg Time
    Europe/Madrid	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Spain Time
    Europe/Malta	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Malta Time
    Europe/Mariehamn	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Åland Islands Time
    Europe/Minsk	Moscow Standard Time	GMT+3	Moscow Summer Time	GMT+3	Moscow Standard Time	Belarus Time
    Europe/Monaco	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Monaco Time
    Europe/Moscow	Moscow Standard Time	GMT+3	Moscow Summer Time	GMT+3	Moscow Standard Time	Moscow Time
    Europe/Oslo	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Norway Time
    Europe/Paris	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	France Time
    Europe/Podgorica	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Montenegro Time
    Europe/Prague	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Czechia Time
    Europe/Riga	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Latvia Time
    Europe/Rome	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Italy Time
    Europe/Samara	Samara Standard Time	GMT+4	Samara Summer Time	GMT+4	Samara Standard Time	Samara Time
    Europe/San_Marino	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	San Marino Time
    Europe/Sarajevo	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Bosnia & Herzegovina Time
    Europe/Saratov	Samara Standard Time	GMT+4	Samara Summer Time	GMT+4	Samara Standard Time	Saratov Time
    Europe/Simferopol	Moscow Standard Time	GMT+3	Moscow Summer Time	GMT+3	Moscow Standard Time	Simferopol Time
    Europe/Skopje	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	North Macedonia Time
    Europe/Sofia	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Bulgaria Time
    Europe/Stockholm	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Sweden Time
    Europe/Tallinn	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Estonia Time
    Europe/Tirane	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Albania Time
    Europe/Ulyanovsk	Samara Standard Time	GMT+4	Samara Summer Time	GMT+4	Samara Standard Time	Ulyanovsk Time
    Europe/Uzhgorod	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Ukraine Time
    Europe/Vaduz	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Liechtenstein Time
    Europe/Vatican	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Vatican City Time
    Europe/Vienna	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Austria Time
    Europe/Vilnius	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Lithuania Time
    Europe/Volgograd	Moscow Standard Time	GMT+3	Moscow Summer Time	GMT+3	Moscow Standard Time	Volgograd Time
    Europe/Warsaw	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Poland Time
    Europe/Zagreb	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Croatia Time
    Europe/Zaporozhye	Eastern European Standard Time	GMT+2	Eastern European Summer Time	GMT+3	Eastern European Time	Ukraine Time
    Europe/Zurich	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Switzerland Time
    GMT	Greenwich Mean Time	GMT	Greenwich Mean Time	GMT	Greenwich Mean Time	GMT
    Indian/Antananarivo	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Madagascar Time
    Indian/Chagos	Indian Ocean Time	GMT+6	GMT+06:00	GMT+6	Indian Ocean Time	Chagos Archipelago Time
    Indian/Christmas	Christmas Island Time	GMT+7	GMT+07:00	GMT+7	Christmas Island Time	Christmas Island Time
    Indian/Cocos	Cocos Islands Time	GMT+6:30	GMT+06:30	GMT+6:30	Cocos Islands Time	Cocos (Keeling) Islands Time
    Indian/Comoro	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Comoros Time
    Indian/Kerguelen	French Southern & Antarctic Time	GMT+5	GMT+05:00	GMT+5	French Southern & Antarctic Time	French Southern Territories Time
    Indian/Mahe	Seychelles Time	GMT+4	GMT+04:00	GMT+4	Seychelles Time	Seychelles Time
    Indian/Maldives	Maldives Time	GMT+5	GMT+05:00	GMT+5	Maldives Time	Maldives Time
    Indian/Mauritius	Mauritius Standard Time	GMT+4	Mauritius Summer Time	GMT+4	Mauritius Standard Time	Mauritius Time
    Indian/Mayotte	East Africa Time	GMT+3	GMT+03:00	GMT+3	East Africa Time	Mayotte Time
    Indian/Reunion	Réunion Time	GMT+4	GMT+04:00	GMT+4	Réunion Time	Réunion Time
    Pacific/Apia	Apia Standard Time	GMT+13	Apia Daylight Time	GMT+13	Apia Standard Time	Samoa Time
    Pacific/Auckland	New Zealand Standard Time	GMT+12	New Zealand Daylight Time	GMT+13	New Zealand Time	New Zealand Time
    Pacific/Bougainville	GMT+11:00	GMT+11	GMT+11:00	GMT+11	Bougainville Time	Bougainville Time
    Pacific/Chatham	Chatham Standard Time	GMT+12:45	Chatham Daylight Time	GMT+13:45	Chatham Time	Chatham Time
    Pacific/Chuuk	Chuuk Time	GMT+10	GMT+10:00	GMT+10	Chuuk Time	Chuuk Time
    Pacific/Easter	Easter Island Standard Time	GMT-6	Easter Island Summer Time	GMT-5	Easter Island Time	Easter Time
    Pacific/Efate	Vanuatu Standard Time	GMT+11	Vanuatu Summer Time	GMT+11	Vanuatu Standard Time	Vanuatu Time
    Pacific/Enderbury	Phoenix Islands Time	GMT+13	GMT+13:00	GMT+13	Phoenix Islands Time	Enderbury Time
    Pacific/Fakaofo	Tokelau Time	GMT+13	GMT+13:00	GMT+13	Tokelau Time	Tokelau Time
    Pacific/Fiji	Fiji Standard Time	GMT+12	Fiji Summer Time	GMT+12	Fiji Standard Time	Fiji Time
    Pacific/Funafuti	Tuvalu Time	GMT+12	GMT+12:00	GMT+12	Tuvalu Time	Tuvalu Time
    Pacific/Galapagos	Galapagos Time	GMT-6	GMT-06:00	GMT-6	Galapagos Time	Galapagos Time
    Pacific/Gambier	Gambier Time	GMT-9	GMT-09:00	GMT-9	Gambier Time	Gambier Time
    Pacific/Guadalcanal	Solomon Islands Time	GMT+11	GMT+11:00	GMT+11	Solomon Islands Time	Solomon Islands Time
    Pacific/Guam	Chamorro Standard Time	GMT+10	GMT+10:00	GMT+10	Chamorro Standard Time	Guam Time
    Pacific/Honolulu	GMT-10:00	HST	GMT-10:00	HDT	Honolulu Time	HST
    Pacific/Johnston	GMT-10:00	HST	GMT-10:00	HDT	Honolulu Time	HST
    Pacific/Kanton	Phoenix Islands Time	GMT+13	GMT+13:00	GMT+13	Phoenix Islands Time	Enderbury Time
    Pacific/Kiritimati	Line Islands Time	GMT+14	GMT+14:00	GMT+14	Line Islands Time	Kiritimati Time
    Pacific/Kosrae	Kosrae Time	GMT+11	GMT+11:00	GMT+11	Kosrae Time	Kosrae Time
    Pacific/Kwajalein	Marshall Islands Time	GMT+12	GMT+12:00	GMT+12	Marshall Islands Time	Kwajalein Time
    Pacific/Majuro	Marshall Islands Time	GMT+12	GMT+12:00	GMT+12	Marshall Islands Time	Marshall Islands Time
    Pacific/Marquesas	Marquesas Time	GMT-9:30	GMT-09:30	GMT-9:30	Marquesas Time	Marquesas Time
    Pacific/Midway	Samoa Standard Time	GMT-11	Samoa Daylight Time	GMT-11	Samoa Standard Time	Midway Time
    Pacific/Nauru	Nauru Time	GMT+12	GMT+12:00	GMT+12	Nauru Time	Nauru Time
    Pacific/Niue	Niue Time	GMT-11	GMT-11:00	GMT-11	Niue Time	Niue Time
    Pacific/Norfolk	Norfolk Island Standard Time	GMT+11	Norfolk Island Daylight Time	GMT+12	Norfolk Island Time	Norfolk Island Time
    Pacific/Noumea	New Caledonia Standard Time	GMT+11	New Caledonia Summer Time	GMT+11	New Caledonia Standard Time	New Caledonia Time
    Pacific/Pago_Pago	Samoa Standard Time	GMT-11	Samoa Daylight Time	GMT-11	Samoa Standard Time	American Samoa Time
    Pacific/Palau	Palau Time	GMT+9	GMT+09:00	GMT+9	Palau Time	Palau Time
    Pacific/Pitcairn	Pitcairn Time	GMT-8	GMT-08:00	GMT-8	Pitcairn Time	Pitcairn Islands Time
    Pacific/Pohnpei	Ponape Time	GMT+11	GMT+11:00	GMT+11	Ponape Time	Pohnpei Time
    Pacific/Ponape	Ponape Time	GMT+11	GMT+11:00	GMT+11	Ponape Time	Pohnpei Time
    Pacific/Port_Moresby	Papua New Guinea Time	GMT+10	GMT+10:00	GMT+10	Papua New Guinea Time	Port Moresby Time
    Pacific/Rarotonga	Cook Islands Standard Time	GMT-10	Cook Islands Half Summer Time	GMT-10	Cook Islands Standard Time	Cook Islands Time
    Pacific/Saipan	Chamorro Standard Time	GMT+10	GMT+10:00	GMT+10	Chamorro Standard Time	Northern Mariana Islands Time
    Pacific/Tahiti	Tahiti Time	GMT-10	GMT-10:00	GMT-10	Tahiti Time	Tahiti Time
    Pacific/Tarawa	Gilbert Islands Time	GMT+12	GMT+12:00	GMT+12	Gilbert Islands Time	Tarawa Time
    Pacific/Tongatapu	Tonga Standard Time	GMT+13	Tonga Summer Time	GMT+13	Tonga Standard Time	Tonga Time
    Pacific/Truk	Chuuk Time	GMT+10	GMT+10:00	GMT+10	Chuuk Time	Chuuk Time
    Pacific/Wake	Wake Island Time	GMT+12	GMT+12:00	GMT+12	Wake Island Time	Wake Time
    Pacific/Wallis	Wallis & Futuna Time	GMT+12	GMT+12:00	GMT+12	Wallis & Futuna Time	Wallis & Futuna Time
    """)

    // Rows that differ from US English.
    private static let englishCA = parse("""
    America/Anchorage	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/Araguaina	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Argentina/Buenos_Aires	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Catamarca	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Cordoba	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Jujuy	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/La_Rioja	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Mendoza	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Rio_Gallegos	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Salta	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/San_Juan	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/San_Luis	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Tucuman	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Argentina/Ushuaia	Argentina Standard Time	GMT-3	Argentina Summer Time	GMT-3	Argentina Standard Time	ART
    America/Asuncion	Paraguay Standard Time	GMT-3	Paraguay Summer Time	PYST	Paraguay Standard Time	PYT
    America/Atikokan	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Standard Time	EST
    America/Bahia	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Bahia_Banderas	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Belem	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Belize	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Bogota	Colombia Standard Time	GMT-5	Colombia Summer Time	COST	Colombia Standard Time	Colombia Time
    America/Boise	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Boise)	MT (Boise)
    America/Cambridge_Bay	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Cambridge Bay)	MT (Cambridge Bay)
    America/Cancun	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Standard Time	EST
    America/Caracas	Venezuela Time	VET	GMT-04:00	GMT-4	Venezuela Time	VET
    America/Cayman	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Standard Time	EST
    America/Chicago	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (United States)	CT (United States)
    America/Chihuahua	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Ciudad_Juarez	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (Ciudad Juárez)	MT (Ciudad Juárez)
    America/Costa_Rica	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Denver	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (United States)	MT (United States)
    America/Detroit	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Edmonton	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/El_Salvador	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Fortaleza	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Grand_Turk	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Guatemala	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Guayaquil	Ecuador Time	ECT	GMT-05:00	GMT-5	Ecuador Time	ECT
    America/Guyana	Guyana Time	GYT	GMT-04:00	GMT-4	Guyana Time	GYT
    America/Indiana/Indianapolis	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Indiana/Knox	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Knox, Indiana)	CT (Knox, Indiana)
    America/Indiana/Marengo	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Indiana/Petersburg	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Indiana/Tell_City	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Tell City, Indiana)	CT (Tell City, Indiana)
    America/Indiana/Vevay	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Indiana/Vincennes	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Indiana/Winamac	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Inuvik	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    America/Iqaluit	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Jamaica	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Standard Time	EST
    America/Juneau	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/Kentucky/Louisville	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Kentucky/Monticello	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Lima	Peru Standard Time	GMT-5	Peru Summer Time	GMT-5	Peru Standard Time	PET
    America/Los_Angeles	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time (United States)	PT (United States)
    America/Maceio	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Managua	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Matamoros	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Matamoros)	CT (Matamoros)
    America/Menominee	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Menominee)	CT (Menominee)
    America/Merida	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Metlakatla	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/Mexico_City	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Miquelon	Saint-Pierre-et-Miquelon Standard Time	PMST	Saint-Pierre-et-Miquelon Daylight Saving Time	PMDT	Saint-Pierre-et-Miquelon Time	PMT
    America/Monterrey	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Montevideo	Uruguay Standard Time	UYT	Uruguay Summer Time	UYST	Uruguay Standard Time	UYT
    America/Montreal	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Nassau	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/New_York	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Nipigon	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Nome	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/Noronha	Fernando de Noronha Standard Time	GMT-2	Fernando de Noronha Summer Time	GMT-2	Fernando de Noronha Standard Time	FNT
    America/North_Dakota/Beulah	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Beulah, North Dakota)	CT (Beulah, North Dakota)
    America/North_Dakota/Center	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Center, North Dakota)	CT (Center, North Dakota)
    America/North_Dakota/New_Salem	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (New Salem, North Dakota)	CT (New Salem, North Dakota)
    America/Ojinaga	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Ojinaga)	CT (Ojinaga)
    America/Panama	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Standard Time	EST
    America/Pangnirtung	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Port-au-Prince	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Rainy_River	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time	CT
    America/Rankin_Inlet	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Rankin Inlet)	CT (Rankin Inlet)
    America/Recife	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Regina	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Resolute	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time (Resolute)	CT (Resolute)
    America/Santa_Isabel	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time (Mexico)	PT (Mexico)
    America/Santarem	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Sao_Paulo	Brasilia Standard Time	GMT-3	Brasilia Summer Time	BRST	Brasilia Standard Time	BRT
    America/Shiprock	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time (United States)	MT (United States)
    America/Sitka	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/St_Johns	Newfoundland Standard Time	NST	Newfoundland Daylight Time	NDT	Newfoundland Time	NT
    America/Swift_Current	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Tegucigalpa	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Standard Time	CST
    America/Thunder_Bay	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Tijuana	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time (Mexico)	PT (Mexico)
    America/Toronto	Eastern Standard Time	EST	Eastern Daylight Saving Time	EDT	Eastern Time	ET
    America/Vancouver	Pacific Standard Time	PST	Pacific Daylight Time	PDT	Pacific Time	PT
    America/Winnipeg	Central Standard Time	CST	Central Daylight Saving Time	CDT	Central Time	CT
    America/Yakutat	Alaska Standard Time	AKST	Alaska Daylight Saving Time	AKDT	Alaska Time	AKT
    America/Yellowknife	Mountain Standard Time	MST	Mountain Daylight Time	MDT	Mountain Time	MT
    Antarctica/Casey	Australian Western Standard Time	AWST	Australian Western Daylight Time	AWDT	Australian Western Standard Time	AWST
    Antarctica/Macquarie	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Eastern Australia Time	AET
    Arctic/Longyearbyen	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Svalbard and Jan Mayen Time
    Asia/Bangkok	Indochina Time	ICT	GMT+07:00	GMT+7	Indochina Time	ICT
    Asia/Brunei	Brunei Darussalam Time	BNT	GMT+08:00	GMT+8	Brunei Darussalam Time	BNT
    Asia/Calcutta	India Standard Time	IST	GMT+05:30	GMT+5:30	India Standard Time	IST
    Asia/Colombo	India Standard Time	IST	GMT+05:30	GMT+5:30	India Standard Time	IST
    Asia/Dhaka	Bangladesh Standard Time	BST	Bangladesh Summer Time	GMT+6	Bangladesh Standard Time	BST
    Asia/Dili	East Timor Time	TLT	GMT+09:00	GMT+9	East Timor Time	TLT
    Asia/Dubai	Gulf Standard Time	Gulf Time	GMT+04:00	GMT+4	Gulf Standard Time	Gulf Time
    Asia/Ho_Chi_Minh	Indochina Time	ICT	GMT+07:00	GMT+7	Indochina Time	ICT
    Asia/Jakarta	Western Indonesia Time	WIB	GMT+07:00	GMT+7	Western Indonesia Time	WIB
    Asia/Jayapura	Eastern Indonesia Time	WIT	GMT+09:00	GMT+9	Eastern Indonesia Time	WIT
    Asia/Kabul	Afghanistan Time	AFT	GMT+04:30	GMT+4:30	Afghanistan Time	AFT
    Asia/Karachi	Pakistan Standard Time	PKT	Pakistan Summer Time	GMT+5	Pakistan Standard Time	PKT
    Asia/Kathmandu	Nepal Time	NPT	GMT+05:45	GMT+5:45	Nepal Time	NPT
    Asia/Katmandu	Nepal Time	NPT	GMT+05:45	GMT+5:45	Nepal Time	NPT
    Asia/Kuala_Lumpur	Malaysia Time	MYT	GMT+08:00	GMT+8	Malaysia Time	MYT
    Asia/Kuching	Malaysia Time	MYT	GMT+08:00	GMT+8	Malaysia Time	MYT
    Asia/Makassar	Central Indonesia Time	WITA	GMT+08:00	GMT+8	Central Indonesia Time	WITA
    Asia/Muscat	Gulf Standard Time	Gulf Time	GMT+04:00	GMT+4	Gulf Standard Time	Gulf Time
    Asia/Phnom_Penh	Indochina Time	ICT	GMT+07:00	GMT+7	Indochina Time	ICT
    Asia/Pontianak	Western Indonesia Time	WIB	GMT+07:00	GMT+7	Western Indonesia Time	WIB
    Asia/Tehran	Iran Standard Time	IRST	Iran Daylight Saving Time	IRDT	Iran Standard Time	IRST
    Asia/Thimphu	Bhutan Time	BTT	GMT+06:00	GMT+6	Bhutan Time	BTT
    Asia/Vientiane	Indochina Time	ICT	GMT+07:00	GMT+7	Indochina Time	ICT
    Atlantic/South_Georgia	South Georgia Time	GMT-2	GMT-02:00	GMT-2	South Georgia Time	South Georgia and South Sandwich Islands Time
    Atlantic/Stanley	Falkland Islands Standard Time	GMT-3	Falkland Islands Summer Time	FKST	Falkland Islands Standard Time	FKT
    Australia/Brisbane	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Australian Eastern Standard Time	AEST
    Australia/Currie	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Eastern Australia Time	AET
    Australia/Eucla	Australian Central Western Standard Time	ACWST	Australian Central Western Daylight Time	ACWDT	Australian Central Western Standard Time	ACWST
    Australia/Hobart	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Eastern Australia Time	AET
    Australia/Lindeman	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Australian Eastern Standard Time	AEST
    Australia/Melbourne	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Eastern Australia Time	AET
    Australia/Perth	Australian Western Standard Time	AWST	Australian Western Daylight Time	AWDT	Australian Western Standard Time	AWST
    Australia/Sydney	Australian Eastern Standard Time	AEST	Australian Eastern Daylight Time	AEDT	Eastern Australia Time	AET
    Europe/Sarajevo	Central European Standard Time	GMT+1	Central European Summer Time	GMT+2	Central European Time	Bosnia and Herzegovina Time
    Indian/Christmas	Christmas Island Time	CXT	GMT+07:00	GMT+7	Christmas Island Time	CXT
    Indian/Cocos	Cocos Islands Time	CCT	GMT+06:30	GMT+6:30	Cocos Islands Time	CCT
    Indian/Kerguelen	French Southern and Antarctic Time	GMT+5	GMT+05:00	GMT+5	French Southern and Antarctic Time	French Southern Territories Time
    Indian/Maldives	Maldives Time	MVT	GMT+05:00	GMT+5	Maldives Time	MVT
    Pacific/Chatham	Chatham Standard Time	CHAST	Chatham Daylight Time	CHADT	Chatham Time	Chatham Time
    Pacific/Easter	Easter Island Standard Time	EAST	Easter Island Summer Time	EASST	Easter Island Time	Easter Time
    Pacific/Galapagos	Galapagos Time	GALT	GMT-06:00	GMT-6	Galapagos Time	GALT
    Pacific/Midway	Samoa Standard Time	GMT-11	Samoan Time	GMT-11	Samoa Standard Time	Midway Time
    Pacific/Pago_Pago	Samoa Standard Time	GMT-11	Samoan Time	GMT-11	Samoa Standard Time	American Samoa Time
    Pacific/Wallis	Wallis and Futuna Time	GMT+12	GMT+12:00	GMT+12	Wallis and Futuna Time	Wallis and Futuna Time
    """)
}
