import Foundation

/// 창 프레임을 화면의 보이는 영역 안에 맞추는 순수 계산. AppKit 없이 테스트하려고
/// 앱 층(OnboardingWindow)에서 떼어 냈다. 좌표는 AppKit 화면 좌표(원점 왼쪽 아래)다.
///
/// 계기: 초기 설정 창이 620×560 고정이라, 쓸 수 있는 높이가 그보다 작은 화면(배율을
/// 키운 외부 모니터 등)에서 아래 버튼 줄이 화면 밖으로 밀려 누를 수 없었다(2026-12 제보).
public enum WindowFit {
    /// - Parameters:
    ///   - frame: 지금 창 프레임(제목 줄 포함).
    ///   - visible: 화면의 보이는 영역(`NSScreen.visibleFrame` — 메뉴 막대·Dock 제외).
    ///   - minimumSize: 창이 줄어들 수 있는 최소 프레임 크기.
    ///   - preferredSize: `recenter`일 때 출발점이 되는 기본 프레임 크기.
    ///   - recenter: 처음 띄울 때처럼 기본 크기에서 시작해 화면 가운데에 둘지.
    ///     아니면 지금 크기·위치를 최소한만 고친다(사용자가 키운 크기는 둔다).
    public static func fittedFrame(
        _ frame: CGRect,
        in visible: CGRect,
        minimumSize: CGSize,
        preferredSize: CGSize,
        recenter: Bool
    ) -> CGRect {
        var size = recenter ? preferredSize : frame.size
        size.width = max(minimumSize.width, min(size.width, visible.width))
        size.height = max(minimumSize.height, min(size.height, visible.height))

        var origin: CGPoint
        if recenter {
            origin = CGPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2)
        } else {
            origin = CGPoint(
                x: min(max(frame.minX, visible.minX), visible.maxX - size.width),
                y: min(max(frame.minY, visible.minY), visible.maxY - size.height)
            )
        }
        // 화면이 최소 크기보다도 작으면 아래가 잘리더라도 위(제목 줄)를 살린다 —
        // 그래야 끌어서 옮기거나 닫을 수 있다.
        if origin.y + size.height > visible.maxY { origin.y = visible.maxY - size.height }
        if origin.x < visible.minX { origin.x = visible.minX }
        // .integral은 반 픽셀 원점을 만나면 크기를 1pt 키우므로 원점만 내림한다.
        return CGRect(x: origin.x.rounded(.down), y: origin.y.rounded(.down), width: size.width, height: size.height)
    }
}
