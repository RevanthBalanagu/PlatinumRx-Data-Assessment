def convert_to_human_readable(total_minutes):
    # The // operator performs integer division to get the number of full hours
    hours = total_minutes // 60
    
    # The % operator (modulo) gives you the remaining minutes left over
    minutes = total_minutes % 60
    
    # Formatting the output to match the assignment examples
    return f"{hours} hrs {minutes} minutes"

# Testing with the assignment examples [cite: 43, 44]
print(convert_to_human_readable(130)) # Expected: 2 hrs 10 minutes
print(convert_to_human_readable(110)) # Expected: 1 hr 50 minutes