import XCTest
@testable import YourAppModuleName // Replace with actual module name in Xcode

final class NotesAppTests: XCTestCase {

    func testIndianMobileValidation() {
        XCTAssertNoThrow(try Validator.validateIndianMobile("9876543210"))
        XCTAssertNoThrow(try Validator.validateIndianMobile("+919876543210"))
        XCTAssertThrowsError(try Validator.validateIndianMobile("1234567890"))
    }

    func testEmailValidation() {
        XCTAssertNoThrow(try Validator.validateEmail("user1234@testmail.com"))
        XCTAssertThrowsError(try Validator.validateEmail("a@b.co"))
        XCTAssertThrowsError(try Validator.validateEmail("user@@domain.com"))
    }

    func testPasswordValidation() {
        // valid: first char lowercase, >=2 upper, >=2 digits, >=1 special, length 8-15, no name
        XCTAssertNoThrow(try Validator.validatePassword("aAB12!cd", userName: "John"))

        XCTAssertThrowsError(try Validator.validatePassword("AAB12!cd", userName: "John")) // first not lowercase
        XCTAssertThrowsError(try Validator.validatePassword("aA1!cd", userName: "John"))   // too short
        XCTAssertThrowsError(try Validator.validatePassword("aab12!cd", userName: "John")) // not enough upper
        XCTAssertThrowsError(try Validator.validatePassword("aABbc!cd", userName: "John")) // not enough digits
        XCTAssertThrowsError(try Validator.validatePassword("aAB12bcd", userName: "John")) // no special
        XCTAssertThrowsError(try Validator.validatePassword("ajohnAB12!", userName: "John")) // contains name
    }

    func testPasswordHashingConsistency() {
        let p1 = "aAB12!cd"
        let p2 = "aAB12!cd"
        let h1 = PasswordEncryptor.hash(p1)
        let h2 = PasswordEncryptor.hash(p2)
        XCTAssertEqual(h1, h2)
    }
}

