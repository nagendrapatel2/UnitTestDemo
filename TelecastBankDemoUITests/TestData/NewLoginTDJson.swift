import Foundation
//
//  NewLoginTDJson.swift
//  TelecastBankDemo
//
//  Created by Rakesh Chandra on 03/12/26.
//

struct NewLoginTDJson: Decodable{
    let username: String
    let password: String
    let verifcationmsg: String
    
}

  func load() throws -> NewLoginTDJson{
    
    //Locate Json File
    let bundle = Bundle(for: NewLoginTest.self)
    
    guard let url = bundle.url(forResource: "TestData", withExtension: "json")
            
    else{
        throw NSError(
            domain: "TestDataError",
            code: 1001,
            userInfo:[
                NSLocalizedDescriptionKey: "Login Test Data file not found"
            ]
            )
        }
    
        // Read Json File
        let data = try Data(contentsOf: url)
        
        // Converting this data into swift object
        
    let testData = try JSONDecoder().decode(NewLoginTDJson.self, from: data)
    return testData
    
    }

    
