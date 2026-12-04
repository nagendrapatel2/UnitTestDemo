import XCTest
//
//  LoginTest.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 03/12/26.
//

final class LoginTest: XCTestCase{
    var loginPage: LoginPage!
    
    override func setUp() {
        super.setUp()
        loginPage = LoginPage()
        loginPage.launchApplicatin()
    }
    
    func testValidLogin() throws{
        
        let testData = try TestDataLoader.load(fileName: "ValidLogin", as: LoginTestData.self)
        loginPage.login(username: testData.username, password: testData.password)
        
        
    }
    
    func testInvalidLogin() throws{
        let testData =  try TestDataLoader.load(fileName: "InvalidLogin", as: LoginTestData.self)
        loginPage.login(username: testData.username, password: testData.password)
    }
    
    // Get Test Data from Environment Variable
    func testEnvData() throws{
        let password = try TestDataLoader.getPassword()
        print(password)
    }
    
    func testE2ELoginTemp() throws{
        // Load test data
            let testData = try TestDataLoader.load(
                fileName: "ValidLogin",
                as: LoginTestData.self
            )

            // Get password
        let password = try TestDataLoader.getPassword()

            // Perform login
            loginPage.login(
                username: testData.username,
                password: password
            )

            // Create Home Page object
            let homePage = HomePage()

            // Assertion 1: Verify Home screen
            XCTAssertTrue(
                homePage.isHomeScreenDisplayed(),
                "Home screen not displayed after login"
            )

            // Assertion 2: Verify welcome message
            XCTAssertEqual(
                homePage.getWelcomeMessage(),
                "Hello Taylor",
                "Incorrect welcome message"
            )
    }
    
    func testE2ELogin() throws {

        let testData = try TestDataLoader.load(
            fileName: "ValidLogin",
            as: LoginTestData.self
        )

        let password = try TestDataLoader.getPassword()

        loginPage.login(
            username: testData.username,
            password: password
//            password: testData.password
        )
        print(XCUIApplication().debugDescription)
        let homePage = HomePage()

        // Stop the test if the Home screen is missing
        guard homePage.isHomeScreenDisplayed() else {

            XCTFail(
                "Home screen not displayed after successful login"
            )

            return
        }

        XCTAssertEqual(
            homePage.getWelcomeMessage(),
            "Hello, Taylor",
            "Incorrect welcome header"
        )
    }
}

