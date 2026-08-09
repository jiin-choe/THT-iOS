//
//  Untitled.swift
//  Falling
//
//  Created by SeungMin on 3/17/25.
//

import SwiftUI

import DSKit

struct TopicView: SwiftUI.View {
  let viewModel: TopicViewModel

  // 안내 방식: 기본은 인테마 회색 캡션(제목 아래 한 줄).
  // 개발용 실행 인자 -tooltipVariant (coach|caption|info) 로 다른 안과 비교 가능.
  // coach = 흰색 말풍선 / caption = 인테마 회색 캡션 / info = ⓘ 아이콘
  private var tooltipVariant: String {
    UserDefaults.standard.string(forKey: "tooltipVariant") ?? "caption"
  }
  private var showsCoachBubble: Bool {
    tooltipVariant == "coach" && !viewModel.hasChosenDailyTopic
  }

  var body: some SwiftUI.View {
    // 툴팁은 레이아웃 공간을 차지하지 않는 오버레이(absolute)로 띄우고,
    // 카드는 셀 상단까지 올라와 CTA가 잘리지 않게 한다
    ZStack(alignment: .top) {
      ScrollView(showsIndicators: false) {
        LazyVStack(spacing: 0) {
          headerView()
          choiceTopicView()
          bottomButtonView()
        }
        .frame(maxWidth: .infinity)
        // 코치마크(흰 말풍선)가 떠 있을 때만 꼬리가 NEW TOPIC과 겹치지 않도록 상단 여백을 더 준다
        .padding(.top, showsCoachBubble ? 48 : 32)
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .background(
          LinearGradient(
            colors: [
              Color(hex: "#1D1D1D"),
              Color(hex: "#161616"),
              Color(hex: "#1D1D1D"),
            ],
            startPoint: .top,
            endPoint: .bottom
          )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
          RoundedRectangle(cornerRadius: 20)
            .inset(by: 1)
            .stroke(
              LinearGradient(
                colors: [
                  Color(hex: "#414141").opacity(0.3),
                  Color(hex: "#1A1A1A").opacity(0.9)
                ],
                startPoint: .top,
                endPoint: .bottom
              ),
              lineWidth: 1
            )
        )
      }

      if showsCoachBubble {
        BubbleView(
          text: "무디와 같은 주제로 이야기할 수 있어요",
          horizontalPadding: 16,
          verticalPadding: 6,
          cornerRadius: 16
        )
        .offset(y: -6)
      }
    }
    .onAppear {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        viewModel.debugAutoStartIfNeeded()
      }
    }
    .onChange(of: viewModel.timerViewModel.isFinished, { oldValue, newValue in
      if oldValue != newValue && newValue {
        viewModel.didFinishDailyTopic()
      }
    })
  }
  
  @ViewBuilder
  private func headerView() -> some SwiftUI.View {
    VStack(spacing: 8) {
      HStack(spacing: 5) {
        Text("NEW TOPIC")
          .font(weight: 500, size: 16, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral400)

        // info 안: NEW TOPIC 옆 ⓘ 아이콘 (탭하면 안내 표시하는 형태)
        if tooltipVariant == "info" && !viewModel.hasChosenDailyTopic {
          Image(systemName: "info.circle")
            .font(.system(size: 14))
            .foregroundStyle(Color.neutral400)
        }
      }

      if let introduction = viewModel.dailyTopicKeyword?.introduction {
        Text(introduction)
          .font(weight: 600, size: 17, lineSpacingPercent: 130)
          .foregroundStyle(Color.neutral50)
      }

      // caption 안: 제목 아래 인테마 회색 캡션
      if tooltipVariant == "caption" && !viewModel.hasChosenDailyTopic {
        Text("무디와 같은 주제로 이야기할 수 있어요")
          .font(weight: 400, size: 13, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral400)
          .padding(.top, 2)
      }
    }
  }
  
  @ViewBuilder
  private func choiceTopicView() -> some SwiftUI.View {
    if let dailyTopicKeyword = viewModel.dailyTopicKeyword {
      Group {
        switch dailyTopicKeyword.type {
        case .oneChoice:
          oneChiceView(
            topicDailyKeyword: dailyTopicKeyword
          )
        case .twoChoice:
          twoMultipleChoiceTopicView(
            topicDailyKeyword: dailyTopicKeyword
          )
        case .fourChoice:
          fourMultipleChoiceTopicView(
            topicDayilKeyword: dailyTopicKeyword
          )
        }
      }
      .padding(.top, 20)
      .padding(.bottom, 20)
    }
  }
  
  @ViewBuilder
  private func oneChiceView(topicDailyKeyword: TopicDailyKeyword) -> some SwiftUI.View {
    if let topic = topicDailyKeyword.fallingTopicList.first {
      Button {
        viewModel.didTapTopicKeyword(topic)
      } label: {
        VStack(spacing: 16) {
          if let url = URL(string: topic.keywordImageURL) {
            KFImage(url)
              .loadDiskFileSynchronously()
              .cacheMemoryOnly()
              .resizable()
              .scaledToFit()
          }
          
          Text(topic.keyword)
            .font(weight: 600, size: 17, lineSpacingPercent: 130)
            .foregroundStyle(Color.neutral50)
            .multilineTextAlignment(.center)
            .lineLimit(2)
        }
        .padding(.horizontal, 31)
        .padding(.vertical, 28)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(0.5)
        .overlay {
          RoundedRectangle(cornerRadius: 24)
            .inset(by: 1)
            .stroke(topic == viewModel.selectedTopic ? Color.primary500 : Color.neutral600, lineWidth: 1)
        }
      }
    }
  }
  
  @ViewBuilder
  private func twoMultipleChoiceTopicView(topicDailyKeyword: TopicDailyKeyword) -> some SwiftUI.View {
    HStack(spacing: 12) {
      ForEach(topicDailyKeyword.fallingTopicList, id: \.index) { dailyKeyword in
        twoMultipleChoiceTopicCell(topic: dailyKeyword)
      }
    }
    .overlay(
      Text("VS")
        .font(weight: 700, size: 24, lineSpacingPercent: 130)
        .foregroundStyle(Color.primary500)
        .padding(.vertical, 10.5)
        .padding(.horizontal, 12.5)
        .background(Color.neutral700)
        .clipShape(RoundedRectangle(cornerRadius: 56))
    )
  }
  
  @ViewBuilder
  private func twoMultipleChoiceTopicCell(topic: DailyKeyword) -> some SwiftUI.View {
    Button {
      viewModel.didTapTopicKeyword(topic)
    } label: {
      VStack(spacing: 0) {
        if let url = URL(string: topic.keywordImageURL) {
          KFImage(url)
            .loadDiskFileSynchronously()
            .cacheMemoryOnly()
            .resizable()
            .scaledToFit()
            .frame(width: 72, height: 72)
            .padding(.bottom, 16)
        }
        
        Text(topic.keyword)
          .font(weight: 400, size: 12, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral300)
          .multilineTextAlignment(.center)
          .lineLimit(1)
        
        Text(topic.talkIssue)
          .font(weight: 600, size: 17, lineSpacingPercent: 130)
          .foregroundStyle(Color.neutral50)
          .multilineTextAlignment(.center)
          .lineLimit(2)
      }
      .frame(maxWidth: .infinity)
      .padding(.vertical, 94.5)
      .clipShape(RoundedRectangle(cornerRadius: 24))
      .overlay(
        RoundedRectangle(cornerRadius: 24)
          .inset(by: 0.5)
          .stroke(viewModel.selectedTopic == topic ? Color.primary500 : Color.neutral600, lineWidth: 1)
      )
    }
  }
  
  @ViewBuilder
  private func fourMultipleChoiceTopicView(topicDayilKeyword: TopicDailyKeyword) -> some SwiftUI.View {
    VStack(spacing: 10) {
      ForEach(topicDayilKeyword.fallingTopicList, id: \.index) { dailyKeyword in
        fourMultipleChoiceTopicCell(topic: dailyKeyword)
      }
    }
  }
  
  @ViewBuilder
  private func fourMultipleChoiceTopicCell(topic: DailyKeyword) -> some SwiftUI.View {
    Button {
      viewModel.didTapTopicKeyword(topic)
    } label: {
      VStack(spacing: 6) {
        HStack(spacing: 2) {
          if let url = URL(string: topic.keywordImageURL) {
            KFImage(url)
              .loadDiskFileSynchronously()
              .cacheMemoryOnly()
              .resizable()
              .scaledToFit()
              .frame(width: 20, height: 20)
          }
          
          Text(topic.keyword)
            .font(weight: 400, size: 12, lineSpacingPercent: 140)
            .foregroundStyle(Color.neutral300)
        }
        
        HStack(spacing: 0) {
          Spacer(minLength: 0)
          Text(highlightedIssue(topic.talkIssue))
            .font(weight: 400, size: 14, lineSpacingPercent: 140)
            .foregroundStyle(Color.neutral50)
          Spacer(minLength: 0)
        }
      }
      .padding(.vertical, 12)
      .padding(.horizontal, 15)
      .background(Color.neutral700)
      .clipShape(RoundedRectangle(cornerRadius: 56))
      .overlay(
        RoundedRectangle(cornerRadius: 56)
          .inset(by: 0.5)
          .stroke(topic == viewModel.selectedTopic ? Color.primary500 : Color.neutral600, lineWidth: 1)
      )
    }
  }
  
  // 문장 속 강조 키워드를 금색으로 표시한다.
  // 강조할 단어는 서버 talkIssue에서 *별표*로 감싸 전달한다고 가정 — 별표가 없으면 전체 기본색으로 자연스럽게 표시.
  // (실서버 연동 시 강조 지정 방식을 별표 마크업 vs 별도 필드 중 확정 필요)
  private func highlightedIssue(_ raw: String) -> AttributedString {
    var result = AttributedString()
    for (i, segment) in raw.components(separatedBy: "*").enumerated() {
      var piece = AttributedString(segment)
      if i % 2 == 1 {
        piece.foregroundColor = Color.primary500
      }
      result.append(piece)
    }
    return result
  }

  @ViewBuilder
  private func bottomButtonView() -> some SwiftUI.View {
    VStack(spacing: 14) {
      Button("시작하기") {
        viewModel.didTapStartButton()
      }
      .buttonStyle(.submit)
      .disabled(viewModel.selectedTopic == nil)
      
      HStack(spacing: 8) {
        Text("다음 주제어까지")
          .font(weight: 400, size: 12, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral300)
        
        Text(viewModel.timerViewModel.formattedTime)
          .font(weight: 500, size: 14, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral50)
      }
    }
  }
}

#Preview {
  let viewModel = TopicViewModel()
  let view = TopicView(viewModel: viewModel)
  view
}
