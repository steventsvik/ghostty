import Testing
import AppKit
import GhosttyKit
@testable import Ghostty

struct QuickTerminalSizeTests {
    private let landscape = CGSize(width: 1920, height: 1080)
    private let portrait = CGSize(width: 1080, height: 1920)

    // MARK: - Size.toPixels

    @Test func percentageIsRelativeToParentDimension() {
        let size = QuickTerminalSize.Size.percentage(25)
        #expect(size.toPixels(parentDimension: 1000) == 250)
        #expect(size.toPixels(parentDimension: 400) == 100)
    }

    @Test func pixelsIgnoreParentDimension() {
        let size = QuickTerminalSize.Size.pixels(300)
        #expect(size.toPixels(parentDimension: 1000) == 300)
        #expect(size.toPixels(parentDimension: 100) == 300)
    }

    // MARK: - Size.init(from:)

    @Test func noneTagIsNil() {
        let cStruct = ghostty_quick_terminal_size_s(
            tag: GHOSTTY_QUICK_TERMINAL_SIZE_NONE,
            value: .init())
        #expect(QuickTerminalSize.Size(from: cStruct) == nil)
    }

    @Test func percentageTagReadsPercentageValue() {
        let cStruct = ghostty_quick_terminal_size_s(
            tag: GHOSTTY_QUICK_TERMINAL_SIZE_PERCENTAGE,
            value: .init(percentage: 50))
        guard case .percentage(let value) = QuickTerminalSize.Size(from: cStruct) else {
            Issue.record("expected a percentage size")
            return
        }
        #expect(value == 50)
    }

    @Test func pixelsTagReadsPixelsValue() {
        let cStruct = ghostty_quick_terminal_size_s(
            tag: GHOSTTY_QUICK_TERMINAL_SIZE_PIXELS,
            value: .init(pixels: 300))
        guard case .pixels(let value) = QuickTerminalSize.Size(from: cStruct) else {
            Issue.record("expected a pixels size")
            return
        }
        #expect(value == 300)
    }

    // MARK: - calculate: defaults

    /// With no configured size, the primary axis is 400pt and the secondary
    /// axis fills the screen.
    @Test(arguments: [QuickTerminalPosition.left, .right])
    func defaultSizeForVerticalEdges(position: QuickTerminalPosition) {
        let size = QuickTerminalSize().calculate(position: position, screenDimensions: landscape)
        #expect(size == CGSize(width: 400, height: 1080))
    }

    @Test(arguments: [QuickTerminalPosition.top, .bottom])
    func defaultSizeForHorizontalEdges(position: QuickTerminalPosition) {
        let size = QuickTerminalSize().calculate(position: position, screenDimensions: landscape)
        #expect(size == CGSize(width: 1920, height: 400))
    }

    @Test func defaultSizeForCenter() {
        let size = QuickTerminalSize()
        #expect(size.calculate(position: .center, screenDimensions: landscape) == CGSize(width: 800, height: 400))
        #expect(size.calculate(position: .center, screenDimensions: portrait) == CGSize(width: 400, height: 800))
    }

    // MARK: - calculate: axis mapping

    /// For left and right, the primary axis is the width.
    @Test(arguments: [QuickTerminalPosition.left, .right])
    func primaryIsWidthForVerticalEdges(position: QuickTerminalPosition) {
        let size = QuickTerminalSize(primary: .percentage(25), secondary: .pixels(500))
        #expect(size.calculate(position: position, screenDimensions: landscape) == CGSize(width: 480, height: 500))
    }

    /// For top and bottom, the primary axis is the height.
    @Test(arguments: [QuickTerminalPosition.top, .bottom])
    func primaryIsHeightForHorizontalEdges(position: QuickTerminalPosition) {
        let size = QuickTerminalSize(primary: .percentage(25), secondary: .pixels(500))
        #expect(size.calculate(position: position, screenDimensions: landscape) == CGSize(width: 500, height: 270))
    }

    /// For center, the primary axis is whichever screen dimension is longer.
    @Test func centerPrimaryFollowsLongerScreenDimension() {
        let size = QuickTerminalSize(primary: .percentage(50), secondary: .percentage(25))
        #expect(size.calculate(position: .center, screenDimensions: landscape) == CGSize(width: 960, height: 270))
        #expect(size.calculate(position: .center, screenDimensions: portrait) == CGSize(width: 270, height: 960))
    }

    /// A square screen is treated as landscape.
    @Test func centerTreatsSquareScreenAsLandscape() {
        let square = CGSize(width: 1000, height: 1000)
        let size = QuickTerminalSize(primary: .pixels(600), secondary: .pixels(300))
        #expect(size.calculate(position: .center, screenDimensions: square) == CGSize(width: 600, height: 300))
    }

    /// Only the missing axis falls back to its default.
    @Test func primaryOnlyKeepsSecondaryDefault() {
        let size = QuickTerminalSize(primary: .pixels(300))
        #expect(size.calculate(position: .left, screenDimensions: landscape) == CGSize(width: 300, height: 1080))
        #expect(size.calculate(position: .top, screenDimensions: landscape) == CGSize(width: 1920, height: 300))
        #expect(size.calculate(position: .center, screenDimensions: landscape) == CGSize(width: 300, height: 400))
    }
}
