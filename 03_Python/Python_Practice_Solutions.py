"""
Python practice — reference solutions
Source: 031_20th December_Practice assignment__Python_imp_practicequestions_1.pdf
Run any block standalone. Each numbered section maps to the PDF.
"""

# =====================================================================
# Q1.  Word-meaning dictionary  +  classroom-count from subject list
# =====================================================================
word_meanings = {
    "table": ["a piece of furniture", "list of facts & figures"],
    "cat": ["a small animal"],
}
print("Q1a meanings dict:", word_meanings)

subjects = ["python", "java", "C++", "python", "javascript",
            "java", "python", "java", "C++", "C"]
# one classroom per unique subject
classrooms_needed = len(set(subjects))
print("Q1b classrooms needed:", classrooms_needed)        # 5

# =====================================================================
# Q2.  Marks of 3 subjects from user  +  storing 9 and 9.0 distinctly
# =====================================================================
def collect_marks():
    marks = {}
    for _ in range(3):
        sub = input("Subject name: ").strip()
        mark = float(input(f"Marks in {sub}: "))
        marks[sub] = mark
    return marks
# Uncomment to run interactively: print(collect_marks())

# 9 and 9.0 compare equal and hash equal, so a normal set collapses them.
# Trick: store them inside a tuple with their type tag.
mixed = {(9, type(9)), (9.0, type(9.0))}
print("Q2 set with 9 and 9.0 distinct:", mixed)

# =====================================================================
# Q3.  Print and search in [1,4,9,...,100]
# =====================================================================
squares = [i * i for i in range(1, 11)]
for el in squares:
    print(el, end=" ")
print()

x = 49
found = False
for el in squares:
    if el == x:
        found = True
        break
print(f"Q3 search {x} found:", found)

# =====================================================================
# Q4.  1..100, 100..1, multiplication table using for + range()
# =====================================================================
for i in range(1, 101):
    print(i, end=" ")
print()

for i in range(100, 0, -1):
    print(i, end=" ")
print()

n = 7
for i in range(1, 11):
    print(f"{n} x {i} = {n * i}")

# =====================================================================
# Q5.  Sum of first n numbers (while) + factorial of first n (for)
# =====================================================================
def sum_first_n(n):
    total, i = 0, 1
    while i <= n:
        total += i
        i += 1
    return total
print("Q5a sum 1..10 =", sum_first_n(10))

def factorial_first_n(n):
    """Return list of factorials 1!, 2!, ..., n!"""
    result, running = [], 1
    for i in range(1, n + 1):
        running *= i
        result.append(running)
    return result
print("Q5b factorials 1..5 =", factorial_first_n(5))

# =====================================================================
# Q6.  Block of small for/while drills
# =====================================================================

# Sum of numbers 1 to 10
s = 0
for i in range(1, 11):
    s += i
print("sum 1..10 =", s)

# Print all elements of a list
lst = [3, 1, 4, 1, 5, 9, 2, 6, 5]
for el in lst:
    print(el, end=" ")
print()

# Product of elements
product = 1
for el in lst:
    product *= el
print("product =", product)

# Even numbers 1..10
for i in range(2, 11, 2):
    print(i, end=" ")
print()

# Reverse 10..1
for i in range(10, 0, -1):
    print(i, end=" ")
print()

# Each char of a string
for c in "Python":
    print(c, end=" ")
print()

# Largest in a list
nums = [12, 45, 7, 89, 23, 67]
largest = nums[0]
for el in nums:
    if el > largest:
        largest = el
print("largest =", largest)

# Average of a list
total = 0
for el in nums:
    total += el
print("average =", total / len(nums))

# All uppercase letters in a string
text = "Hello World, Python Is Fun"
for c in text:
    if c.isupper():
        print(c, end=" ")
print()

# Count vowels in a string
vowels = "aeiouAEIOU"
count = 0
for c in text:
    if c in vowels:
        count += 1
print("vowel count =", count)

# Right-angled triangle of stars
for i in range(1, 6):
    for _ in range(i):
        print("*", end="")
    print()

# Factorial with while
def factorial(n):
    f, i = 1, 1
    while i <= n:
        f *= i
        i += 1
    return f
print("5! =", factorial(5))

# First occurrence of a number using while
target = 89
i = 0
while i < len(nums):
    if nums[i] == target:
        print(f"first index of {target} = {i}")
        break
    i += 1
else:
    print(f"{target} not in list")

# Sum 1..100 with while
total, i = 0, 1
while i <= 100:
    total += i
    i += 1
print("sum 1..100 =", total)

# Primes 1..50
print("primes 1..50:", end=" ")
for n in range(2, 51):
    is_prime = True
    for d in range(2, int(n ** 0.5) + 1):
        if n % d == 0:
            is_prime = False
            break
    if is_prime:
        print(n, end=" ")
print()

# Divisible by 3 or 5 in 1..20
print("div 3 or 5 in 1..20:", [i for i in range(1, 21) if i % 3 == 0 or i % 5 == 0])

# Squares of 1..5 via comprehension
print("squares 1..5 =", [i * i for i in range(1, 6)])

# Fibonacci up to 10th term
a, b, fib = 0, 1, []
while len(fib) < 10:
    fib.append(a)
    a, b = b, a + b
print("fib first 10 =", fib)

# Common elements between two lists
a = [1, 2, 3, 4, 5, 6]
b = [4, 5, 6, 7, 8]
common = []
for x in a:
    if x in b:
        common.append(x)
print("common =", common)

# Print until negative encountered
seq = [3, 7, 2, 8, -1, 9, 4]
i = 0
while i < len(seq) and seq[i] >= 0:
    print(seq[i], end=" ")
    i += 1
print()

# 1..5 skipping 3 with continue
for i in range(1, 6):
    if i == 3:
        continue
    print(i, end=" ")
print()

# 1..10 stop when divisible by 4 (break)
for i in range(1, 11):
    if i % 4 == 0:
        break
    print(i, end=" ")
print()

# Odd 1..10 with continue + completion message
for i in range(1, 11):
    if i % 2 == 0:
        continue
    print(i, end=" ")
else:
    print("\nloop completed")

# 1..10 break on even, with else clause
for i in range(1, 11):
    if i % 2 == 0:
        print(f"\nstopped at first even: {i}")
        break
    print(i, end=" ")
else:
    print("no even found")
