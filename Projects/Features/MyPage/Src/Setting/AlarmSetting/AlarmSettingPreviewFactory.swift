import Domain
import RxSwift
import UIKit

public enum AlarmSettingPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let setting = AlarmSetting(
      serviceSettings: [
        .newMatchSuccessAlarm: true,
        .likeMeAlarm: true,
        .newConversationAlarm: false,
        .talkAlarm: true
      ],
      marketingAgreement: false,
      lastUpdated: nil
    )

    let fetch: AlarmSettingViewModel.Fetch = {
      switch step {
      case "loading":
        return .never()
      case "error":
        return .error(AlarmSettingPreviewError.syntheticFailure)
      default:
        return .just(setting)
      }
    }

    let viewModel = AlarmSettingViewModel(
      fetch: fetch,
      save: { _ in .empty() },
      initialDraftMutation: step == "changed" ? .likeMeAlarm : nil
    )
    let permissionState: SystemNotificationPermissionState = switch step {
    case "permission-undecided": .notDetermined
    case "permission-denied": .denied
    case "permission-allowed": .allowed
    default: .allowed
    }
    return AlarmSettingViewController(
      viewModel: viewModel,
      permissionFetch: { completion in completion(permissionState) },
      permissionAction: { _ in }
    )
  }
}

private enum AlarmSettingPreviewError: Error {
  case syntheticFailure
}
