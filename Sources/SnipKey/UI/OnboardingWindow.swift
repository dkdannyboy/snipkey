import AppKit
import SwiftUI
import SnipKeyKit

/// 초기 설정(온보딩) 창을 만들고 화면에 맞춘다.
///
/// 예전 창은 620×560(제목 줄 포함 약 588pt) 고정 크기에 크기 조절도 안 됐다. 쓸 수 있는
/// 높이가 그보다 작은 화면 — 배율을 키운 외부 모니터(예: 1080p를 1152×648로), 저해상도
/// 모니터, Dock이 아래에 있는 화면 — 에서는 아래쪽 버튼 줄이 화면 밖이나 Dock 뒤로
/// 밀려 누를 수 없었고, 메뉴 막대 위로는 창을 끌어올릴 수도 없어 빠져나갈 길이 없었다.
/// 그래서 창을 (1) 띄울 때와 다른 화면으로 옮길 때 그 화면의 보이는 영역 안에 맞추고,
/// (2) 크기 조절을 허용한다. 본문은 OnboardingView 안에서 스크롤된다.
enum OnboardingWindow {
    /// 넉넉한 화면에서의 기본 콘텐츠 크기(예전과 같다).
    static let preferredContentSize = NSSize(width: 620, height: 560)
    /// 이보다 작게 줄이면 버튼 줄과 본문 한두 줄밖에 안 남는다.
    static let minimumContentSize = NSSize(width: 520, height: 320)

    static func make<Content: View>(rootView: Content, title: String) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: preferredContentSize),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = title
        let host = NSHostingView(rootView: rootView)
        // 기본값(.standardBounds)은 SwiftUI의 이상적 크기로 창을 밀어 키울 수 있다.
        // 창 크기는 여기서 정하고, SwiftUI는 최소 크기만 알려 준다.
        host.sizingOptions = [.minSize]
        window.contentView = host
        window.contentMinSize = minimumContentSize
        window.isReleasedWhenClosed = false
        fit(window, on: NSScreen.main, recenter: true)
        return window
    }

    /// 창을 `screen`의 보이는 영역(메뉴 막대·Dock 제외) 안에 들어가도록 줄이고 옮긴다.
    /// 계산은 `WindowFit.fittedFrame`(SnipKeyKit, 단위 테스트 있음)이 한다.
    static func fit(_ window: NSWindow, on screen: NSScreen?, recenter: Bool = false) {
        guard let visible = (screen ?? window.screen ?? NSScreen.main)?.visibleFrame else { return }
        let frame = WindowFit.fittedFrame(
            window.frame,
            in: visible,
            minimumSize: window.frameRect(forContentRect: NSRect(origin: .zero, size: minimumContentSize)).size,
            preferredSize: window.frameRect(forContentRect: NSRect(origin: .zero, size: preferredContentSize)).size,
            recenter: recenter
        )
        if frame != window.frame {
            window.setFrame(frame, display: true)
        }
    }
}
