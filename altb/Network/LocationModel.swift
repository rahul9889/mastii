
import Foundation
struct LocationModel : Codable {
	let ip : String?
	let continentCode : String?
	let continentName : String?
	let countryCode : String?
	let countryName : String?
	let countryNameNative : String?
	let officialCountryName : String?
	let regionCode : String?
	let regionName : String?
	let cityGeoNameId : Int?
	let city : String?
	let postalCode : String?
	let latitude : Double?
	let longitude : Double?
	let capital : String?
	let phoneCode : String?
	let countryFlagEmoj : String?
	let countryFlagEmojUnicode : String?
	let borders : [String]?
	let topLevelDomains : [String]?
    let conn: Connect?

	enum CodingKeys: String, CodingKey {

		case ip = "ip"
		case continentCode = "continentCode"
		case continentName = "continentName"
		case countryCode = "countryCode"
		case countryName = "countryName"
		case countryNameNative = "countryNameNative"
		case officialCountryName = "officialCountryName"
		case regionCode = "regionCode"
		case regionName = "regionName"
		case cityGeoNameId = "cityGeoNameId"
		case city = "city"
		case postalCode = "postalCode"
		case latitude = "latitude"
		case longitude = "longitude"
		case capital = "capital"
		case phoneCode = "phoneCode"
		case countryFlagEmoj = "countryFlagEmoj"
		case countryFlagEmojUnicode = "countryFlagEmojUnicode"
		case borders = "borders"
		case topLevelDomains = "topLevelDomains"
        case conn = "connection"
	}
    
    init(regionName: String) {
        self.regionName = regionName
        
        ip = nil
        continentCode = nil
        continentName = nil
        countryCode = nil
        countryName = nil
        countryNameNative = nil
        officialCountryName = nil
        regionCode = nil
        cityGeoNameId = nil
        city = nil
        postalCode = nil
        latitude = nil
        longitude = nil
        capital = nil
        phoneCode = nil
        countryFlagEmoj = nil
        countryFlagEmojUnicode  = nil
        borders = nil
        topLevelDomains = nil
        conn = nil
    }
    
    init() {
        regionName = nil
        ip = nil
        continentCode = nil
        continentName = nil
        countryCode = nil
        countryName = nil
        countryNameNative = nil
        officialCountryName = nil
        regionCode = nil
        cityGeoNameId = nil
        city = nil
        postalCode = nil
        latitude = nil
        longitude = nil
        capital = nil
        phoneCode = nil
        countryFlagEmoj = nil
        countryFlagEmojUnicode  = nil
        borders = nil
        topLevelDomains = nil
        conn = nil
    }

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		ip = try values.decodeIfPresent(String.self, forKey: .ip)
		continentCode = try values.decodeIfPresent(String.self, forKey: .continentCode)
		continentName = try values.decodeIfPresent(String.self, forKey: .continentName)
		countryCode = try values.decodeIfPresent(String.self, forKey: .countryCode)
		countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
		countryNameNative = try values.decodeIfPresent(String.self, forKey: .countryNameNative)
		officialCountryName = try values.decodeIfPresent(String.self, forKey: .officialCountryName)
		regionCode = try values.decodeIfPresent(String.self, forKey: .regionCode)
		regionName = try values.decodeIfPresent(String.self, forKey: .regionName)
		cityGeoNameId = try values.decodeIfPresent(Int.self, forKey: .cityGeoNameId)
		city = try values.decodeIfPresent(String.self, forKey: .city)
		postalCode = try values.decodeIfPresent(String.self, forKey: .postalCode)
		latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
		longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
		capital = try values.decodeIfPresent(String.self, forKey: .capital)
		phoneCode = try values.decodeIfPresent(String.self, forKey: .phoneCode)
		countryFlagEmoj = try values.decodeIfPresent(String.self, forKey: .countryFlagEmoj)
		countryFlagEmojUnicode = try values.decodeIfPresent(String.self, forKey: .countryFlagEmojUnicode)
		borders = try values.decodeIfPresent([String].self, forKey: .borders)
		topLevelDomains = try values.decodeIfPresent([String].self, forKey: .topLevelDomains)
        conn = try values.decodeIfPresent(Connect.self, forKey: .conn)
	}
}

struct Connect: Codable {
    let asn: Int?
    let isp: String?
    
    init(from decoder: Decoder) throws{
        let values = try decoder.container(keyedBy: CodingKeys.self)
        asn = try values.decodeIfPresent(Int.self, forKey: .asn)
        isp = try values.decodeIfPresent(String.self, forKey: .isp)
    }
}
