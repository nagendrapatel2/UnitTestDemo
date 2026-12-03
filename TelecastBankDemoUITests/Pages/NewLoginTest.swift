//
//  NewLoginTest.swift
//  TelecastBankDemo
//
//  Created by NAGENDRA KUMAR PATEL on 03/12/26.
//

import XCTest
//
//  NewLoginTest.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 27/11/26.
//
 
final class NewLoginTest: XCTestCase{
    var newLoginPage: NewLogin!
    
    override func setUp() {
        super.setUp()
        newLoginPage = NewLogin()
        newLoginPage.launchApplicatin()
    }
    
    func testValidLogin(){
        
        newLoginPage.enetUsername("myemail@mail.com")
        newLoginPage.enterPassword("Welcome123")
        newLoginPage.clickLoginBtn()
    }
}
 
