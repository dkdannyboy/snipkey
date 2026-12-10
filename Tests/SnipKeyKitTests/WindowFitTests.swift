import XCTest
@testable import SnipKeyKit

/// 초기 설정 창이 화면보다 커서 아래 버튼 줄이 화면 밖으로 밀리던 버그(2026-12 제보)의
/// 회귀 테스트. 핵심 불변식: 화면이 최소 크기 이상이면 창 전체(특히 아래 가장자리)가
/// 보이는 영역 안에 있다.
final class WindowFitTests: XCTestCase {
    /// 온보딩 창의 실제 값: 콘텐츠 620×560 / 520×320 + 제목 줄 28pt.
    private let preferred = CGSize(width: 620, height: 588)
    private let minimum = CGSize(width: 520, height: 348)

    private func fit(_ frame: CGRect, _ visible: CGRect, recenter: Bool) -> CGRect {
        WindowFit.fittedFrame(frame, in: visible, minimumSize: minimum, preferredSize: preferred, recenter: recenter)
    }

    private func assertInside(_ f: CGRect, _ visible: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(f.minY, visible.minY, "bottom edge (button row) below visible area", file: file, line: line)
        XCTAssertLessThanOrEqual(f.maxY, visible.maxY, "title bar above visible area", file: file, line: line)
        XCTAssertGreaterThanOrEqual(f.minX, visible.minX, file: file, line: line)
        XCTAssertLessThanOrEqual(f.maxX, visible.maxX, file: file, line: line)
    }

    /// 제보 상황: 1080p 외부 모니터를 "더 큰 텍스트"(1152×648)로 쓰고, 메뉴 막대 25pt와
    /// 아래 Dock 70pt를 빼면 보이는 높이가 553pt — 예전 588pt 창이 들어가지 않는다.
    func testShrinksToFitShortExternalMonitor() {
        let visible = CGRect(x: 1440, y: 70, width: 1152, height: 553)
        let f = fit(CGRect(x: 0, y: 0, width: 620, height: 588), visible, recenter: true)
        assertInside(f, visible)
        XCTAssertEqual(f.height, 553)
        XCTAssertEqual(f.width, 620)
    }

    /// 넉넉한 화면에서는 예전과 같은 크기로, 가운데에 뜬다.
    func testKeepsPreferredSizeOnLargeScreen() {
        let visible = CGRect(x: 0, y: 0, width: 3008, height: 1667)
        let f = fit(.zero, visible, recenter: true)
        XCTAssertEqual(f.size, preferred)
        XCTAssertEqual(f.midX, visible.midX, accuracy: 1)
        XCTAssertEqual(f.midY, visible.midY, accuracy: 1)
    }

    /// 큰 모니터에서 작은 화면으로 끌어 온 창: 크기를 줄이고 화면 안으로 옮긴다.
    func testMovedToSmallerScreenIsPulledInside() {
        let visible = CGRect(x: 0, y: 0, width: 1280, height: 600)
        let tall = CGRect(x: 900, y: -300, width: 620, height: 1200)
        let f = fit(tall, visible, recenter: false)
        assertInside(f, visible)
        XCTAssertEqual(f.height, 600)
    }

    /// 이미 화면 안에 있는 창은 건드리지 않는다 — 사용자가 키운 크기·위치를 존중한다.
    func testLeavesWindowThatAlreadyFitsAlone() {
        let visible = CGRect(x: 0, y: 0, width: 2560, height: 1415)
        let userSized = CGRect(x: 100, y: 200, width: 900, height: 1000)
        XCTAssertEqual(fit(userSized, visible, recenter: false), userSized)
    }

    /// 최소 크기보다 작은 화면: 다 들어갈 수는 없으니 제목 줄을 화면 안에 남겨
    /// 끌어서 옮길 수 있게 한다.
    func testTinyScreenKeepsTitleBarReachable() {
        let visible = CGRect(x: 0, y: 0, width: 800, height: 300)
        let f = fit(.zero, visible, recenter: true)
        XCTAssertEqual(f.height, minimum.height)
        XCTAssertEqual(f.width, preferred.width)
        XCTAssertEqual(f.maxY, visible.maxY)
    }
}
