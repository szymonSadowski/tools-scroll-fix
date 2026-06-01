import Foundation
import CoreGraphics
import ApplicationServices

// Passed via userInfo so the timeout handler can re-enable the tap
final class TapHolder {
    var tap: CFMachPort?
}

let holder = TapHolder()

func callback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap = userInfo.flatMap({ Unmanaged<TapHolder>.fromOpaque($0).takeUnretainedValue().tap }) {
            CGEvent.tapEnable(tap: tap, enable: true)
        }
        return nil
    }

    guard type == .scrollWheel else { return Unmanaged.passRetained(event) }

    let phase = event.getIntegerValueField(.scrollWheelEventScrollPhase)
    let momentumPhase = event.getIntegerValueField(.scrollWheelEventMomentumPhase)

    // Mouse wheel: no phase, no momentum phase. Trackpad always has one or the other.
    guard phase == 0 && momentumPhase == 0 else { return Unmanaged.passRetained(event) }

    let d1 = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
    let d2 = event.getIntegerValueField(.scrollWheelEventDeltaAxis2)
    let pd1 = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)
    let pd2 = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2)

    event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: -d1)
    event.setIntegerValueField(.scrollWheelEventDeltaAxis2, value: -d2)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: -pd1)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: -pd2)

    return Unmanaged.passRetained(event)
}

// Check / request Accessibility permission
let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
guard AXIsProcessTrustedWithOptions(options) else {
    print("ScrollFix needs Accessibility permission.")
    print("Grant it in System Preferences → Privacy & Security → Accessibility, then relaunch.")
    exit(1)
}

let eventMask = CGEventMask(1 << CGEventType.scrollWheel.rawValue)
let userInfoPtr = Unmanaged.passRetained(holder).toOpaque()

guard let tap = CGEvent.tapCreate(
    tap: .cgSessionEventTap,
    place: .headInsertEventTap,
    options: .defaultTap,
    eventsOfInterest: eventMask,
    callback: callback,
    userInfo: userInfoPtr
) else {
    print("Failed to create event tap. Is Accessibility permission granted?")
    exit(1)
}

holder.tap = tap

let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
CGEvent.tapEnable(tap: tap, enable: true)

print("ScrollFix running — natural scrolling on trackpad, traditional on mouse.")
CFRunLoopRun()
