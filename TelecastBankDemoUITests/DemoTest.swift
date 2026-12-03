import XCTest
//
//  DemoTest.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 27/11/26.
//


final class DemoTest: XCTestCase{
    
    override func setUp(){
        super.setUp()
        print("Test Started")
    }
    
    override func tearDown(){
        print("Test Completed")
        super.tearDown()
    }
    
    func testOne(){
        print("Test Once Executing....")
        XCTAssertTrue(true)
        //if i m not reaching to end program
    }
    func testTwo(){
        print("Test Two Executing")
        XCTAssertTrue(true)
    }
}
