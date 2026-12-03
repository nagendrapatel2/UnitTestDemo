import XCTest
//
//  LoginPage.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 27/11/26.
//

class LoginPage{
    let app: XCUIApplication
    
    // Elements
    var emailField: XCUIElement{
        app.textFields["login.emailField"]
    }
    
    var passwordField: XCUIElement{
        app.secureTextFields["login.passwordField"]
    }
    
    var loginButton: XCUIElement{
        app.buttons["login.signInButton"]
    }
    
    
    //Constructor
    init(app: XCUIApplication) {
        self.app = app
    }
    
    //Re-usable method to operate on those elements
    
    func enterEmail(_ email: String){
        emailField.tap()
        emailField.typeText("")
        emailField.typeText(email)
        
        
    }
    
    func enterPwd(_ password: String){
        passwordField.tap()
        passwordField.typeText("")
        passwordField.typeText(password)
    }
    
    func clickLoginBtn(){
        XCTAssertTrue(loginButton.exists)
        loginButton.tap()
    }
}
