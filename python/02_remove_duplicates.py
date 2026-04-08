def remove_duplicates(input_string):
    unique_string = ""
    
    # We use a 'for' loop to check every character one by one as requested 
    for character in input_string:
        # We only add the character to our new string if it isn't already there
        if character not in unique_string:
            unique_string += character
            
    return unique_string

# Testing the logic
test_input = "platinumrx"
print(f"Original: {test_input}")
print(f"Unique String: {remove_duplicates(test_input)}")