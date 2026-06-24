//
//  AKTelephoneNumberFormatter.m
//  Telephone
//
//  Copyright © 2008-2016 Alexey Kuznetsov
//  Copyright © 2016-2022 64 Characters
//
//  Telephone is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  Telephone is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//

#import "AKTelephoneNumberFormatter.h"

#import "Telephone-Swift.h"


@implementation AKTelephoneNumberFormatter

- (NSString *)stringForObjectValue:(id)anObject {
    if (![anObject isKindOfClass:[NSString class]]) {
        return nil;
    }
    // Format with Google's libphonenumber metadata (German numbering plan).
    return [GermanPhoneNumberFormatter formattedStringFromNumber:anObject];
}

- (BOOL)getObjectValue:(id *)anObject forString:(NSString *)string errorDescription:(NSString **)error {
    BOOL returnValue = NO;
    
    NSMutableCharacterSet *phoneNumberCharacterSet
        = [NSMutableCharacterSet characterSetWithCharactersInString:@"0123456789"];
    NSScanner *scanner = [NSScanner scannerWithString:string];
    NSMutableString *telephoneNumber = [[NSMutableString alloc] init];
    
    if ([string hasPrefix:@"+"]) {
        [telephoneNumber appendString:@"+"];
        [scanner setScanLocation:1];
    } else {
        // If the number is not in the international format, allow asterisk and
        // number sign.
        [phoneNumberCharacterSet addCharactersInString:@"*#"];
    }
    
    NSString *aString;
    while (![scanner isAtEnd]) {
        [scanner scanUpToCharactersFromSet:phoneNumberCharacterSet intoString:NULL];
        BOOL scanned = [scanner scanCharactersFromSet:phoneNumberCharacterSet intoString:&aString];
        if (scanned) {
            [telephoneNumber appendString:aString];
        }
    }
    
    if ([telephoneNumber length] > 0) {
        returnValue = YES;
        if (anObject != NULL) {
            *anObject = [telephoneNumber copy];
        }
    } else if (error != NULL) {
        *error = [NSString stringWithFormat:@"Couldn't convert \"%@\" to telephone number", string];
    }
    
    return returnValue;
}

- (NSString *)telephoneNumberFromString:(NSString *)string {
    NSString *telephoneNumber, *error;
    BOOL converted = [self getObjectValue:&telephoneNumber forString:string errorDescription:&error];
    if (converted) {
        return telephoneNumber;
    } else {
        NSLog(@"%@", error);
        return nil;
    }
}

@end
