# Bash DBMS

## Project Overview

A simple Database Management System (DBMS) built using Bash scripting as part of the ITI Data Science program.

The project allows users to manage databases and tables through a graphical user interface (GUI) using **Zenity**.

### Features

- Create, list, select, rename, and drop databases.
- Create and drop tables.
- Define table columns and data types (`int` and `string`).
- Specify a primary key when creating a table.
- Select all table data.
- Select specific columns using a column range.
- GUI-based interaction using Zenity.

## Requirements

- Linux operating system.
- Bash.
- Zenity.

### Install Zenity

On Ubuntu or Debian-based distributions, run:

```bash
sudo apt update
sudo apt install zenity
```

## How to Run

Navigate to the project directory and execute the main script:

```bash
git clone https://github.com/ahmedelshwady/DBMS-bash-script-project-iti.git
cd /home/$USER/iti/bash_script/project
./main.sh
```

Alternatively, if you encounter a permission error, make the script executable first:

```bash
chmod +x main.sh
./main.sh
```

## Technologies Used

- Bash Scripting
- Linux
- Zenity
- AWK

## Project Purpose

This project was developed to practice Bash scripting, Linux commands, file handling, input validation, and database management concepts.

