import Flutter
import UIKit
import XCTest

@testable import qasimha_checkout

class RunnerTests: XCTestCase {

  func testHandleReturnWithoutPendingCheckoutIsFalse() {
    let url = URL(string: "myshop://qasimha/return?status=confirmed")!
    XCTAssertFalse(QasimhaCheckoutPlugin.handleReturn(url))
  }
}
