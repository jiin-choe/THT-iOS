import Foundation

public struct CoarseRegionOption: Codable, Equatable, Hashable {
  public let address: String
  public let regionCode: Int

  public init?(address: String, regionCode: Int) {
    let address = address.trimmingCharacters(in: .whitespacesAndNewlines)
    guard address.isEmpty == false, address.count <= 60, regionCode > 0 else { return nil }
    self.address = address
    self.regionCode = regionCode
  }

  public var shortSignupLocation: LocationReq {
    LocationReq(address: address, regionCode: regionCode, lat: 0, lon: 0)
  }
}

public enum PreviewCoarseRegionCatalog {
  public static let options: [CoarseRegionOption] = [
    CoarseRegionOption(address: "서울특별시 마포구", regionCode: 11440),
    CoarseRegionOption(address: "경기도 성남시 분당구", regionCode: 41135),
    CoarseRegionOption(address: "부산광역시 해운대구", regionCode: 26350)
  ].compactMap { $0 }
}
