def remove_duplicates(s: str) -> str:
    result = ""
    for ch in s:
        if ch not in result:  # using loop as requested
            result += ch
    return result


if __name__ == "__main__":
    s = input("Enter a string: ")
    unique = remove_duplicates(s)
    print("Unique string:", unique)