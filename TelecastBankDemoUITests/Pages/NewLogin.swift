import XCTest

//
//  NewLogin.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 27/11/26.
//

class NewLogin{
    
    let app = XCUIApplication()
    
    //UI ELement
    let usernameField: XCUIElement
    let passwordField: XCUIElement
    let loginBtn: XCUIElement
    
    //Constructor
    init(){
        usernameField = app.textFields["login.emailField"]
//        usernameField = app.textFields["login.emailField"]
        passwordField = app.secureTextFields["login.passwordField"]
        loginBtn = app.buttons["login.signInButton"]
        
    }
    
    func launchApplicatin(){
        app.launch()
    }
    
    func enetUsername(_ username: String){
        XCTAssertTrue(usernameField.exists)
        clearUserNameTextField()
        usernameField.typeText(username)
        
    }
    
    func verifyAllElements(){
        XCTAssertTrue(passwordField.exists)
        XCTAssertTrue(usernameField.exists)
        
    }
    
    func enterPassword(_ password: String){
        XCTAssert(passwordField.exists)
        passwordField.tap()
        passwordField.typeText("")
        passwordField.typeText(password)
    }
    
    func clickLoginBtn(){
        loginBtn.tap()
    }
    
    func clearUserNameTextField(){
        usernameField.tap()
        let currentText = usernameField.value as? String ?? ""
        
        let deleteString = String(
            repeating: XCUIKeyboardKey.delete.rawValue,
            count: currentText.count
        )
        usernameField.typeText(deleteString)
        
    }
}
