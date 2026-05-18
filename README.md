# Student Record Management System (SRMS)
### x86 MASM Assembly Language | COAL Final Project

## Student Info
- **Name:** Abdul Moiz Israr
- **Reg No:** SP24-BCS-002
- **Class:** BCS-5A
- **University:** COMSATS University Islamabad
- **Course:** CS-301 Computer Organization & Assembly Language
- **Instructor:** Sir Taimoor Shehzad

## Project Overview
A fully functional console-based Student Record Management
System built entirely in x86 MASM Assembly Language using
the Irvine32 library for Windows.

## Features
- Add Student Records (Name, Roll No, 5 Subject Marks)
- Display All Records with Grades and CGPA
- Search Student by Roll Number
- Update Subject Marks
- Delete Student Record
- Calculate CGPA for all students
- Sort by CGPA - Bubble Sort (Custom Proc 1)
- Count Pass/Fail Statistics (Custom Proc 2)
- Find Highest CGPA Student (Custom Proc 3)
- Find Lowest CGPA Student (Custom Proc 4)

## Technologies Used
- Language: x86 MASM Assembly
- Library: Irvine32
- IDE: Visual Studio 2022
- Platform: Windows x86 (Win32)

## How to Run
1. Install Visual Studio 2022
2. Install Irvine32 library at C:\Irvine
3. Open project in VS2022
4. Set platform to x86/Win32
5. Build and Run (Ctrl+F5)

## CGPA Calculation
- Marks >= 90 → A (4.0)
- Marks >= 80 → B (3.0)
- Marks >= 70 → C (2.0)
- Marks >= 60 → D (1.0)
- Marks < 60  → F (0.0)
- CGPA = Sum of Grade Points / 5

## Project Structure
- 6 Standard Procedures (Irvine32 based)
- 4 Custom Procedures (Student written)
- Max 10 student records
- 30 bytes per record in flat array
