import Foundation

struct LocationSettingsPresentation: Equatable {
  let displayedRegion: String
  let purposeText: String
  let boundaryText: String
  let preciseLocationReadAllowed: Bool
  let mutationAllowed: Bool
}

enum LocationSettingsSafetyPolicy {
  static func make(address: String?) -> LocationSettingsPresentation {
    LocationSettingsPresentation(
      displayedRegion: coarseRegion(from: address),
      purposeText: "가까운 지역의 추천에 사용하는 지역 단위 정보예요. 프로필에는 정밀 좌표가 공개되지 않아요.",
      boundaryText: "현재 버전은 기기의 현재 위치를 읽거나 정밀 좌표를 서버로 보내지 않아요. 지역 변경은 최소 수집 방식이 준비된 뒤 제공할 예정이에요.",
      preciseLocationReadAllowed: false,
      mutationAllowed: false
    )
  }

  private static func coarseRegion(from address: String?) -> String {
    let components = (address ?? "")
      .split(whereSeparator: \.isWhitespace)
      .map(String.init)

    guard components.isEmpty == false else { return "설정된 지역 없음" }
    return components.prefix(2).joined(separator: " ")
  }
}
