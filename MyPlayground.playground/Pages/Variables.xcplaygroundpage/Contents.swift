import Foundation

// Constant
let someConstant: Bool = true

// Variable
var someVariable: Bool = true

// Cannot assign to value: 'someConstant' is a 'let' constant
// someConstant = false

someVariable = false

var myNumber: Double = 1.1234
print(myNumber)
myNumber = 2
print(myNumber)
myNumber = 3145
print(myNumber)
myNumber = 234
print(myNumber)

// if Statements

var userIsPremium: Bool = true
 if userIsPremium == true {
    print("1 - User is premium")
 } else {
     print("1.1 - User is not premium")
 }

if userIsPremium == false {
    print("2 - User is not premium")
}

if !userIsPremium {
    print("3 - User is not premium")
}



