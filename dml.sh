#! /usr/bin/bash
echo you are now inside $selectedDb database

select option in createTable show_tables dropTable selectRow insertRow updateRow deleteRow exit
do 
case $option in

"exit")
    break
;;

"createTable")
    while true
    do
        read -p "Enter table name: " tableName

        if [[ $tableName == +([a-zA-Z0-9_-]) ]]; then
            break
        else
            echo "Invalid name! Use only letters, numbers, _ and -."
        fi
    done
    
    if [ -f "./databases/$current_database/$tableName" ]; then
        echo "Table already exists."
    else
        touch "./databases/$current_database/$tableName" 
        touch "./databases/$current_database/.$tableName"
        . ./create_table.sh
    fi
;;

"show_tables")
    if [[ $(ls ./databases/$current_database) == "" ]]; then
        echo "No tables found in the database."
    else
        ls ./databases/$current_database
    fi
;;


"dropTable")
    read -p "Enter table name to drop: " tableName
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        echo "Table does not exist."
    elif [ ! -u "./databases/$current_database/" ]; then
        echo "You are not allowed to drop tables in this database."
    else
        rm "./databases/$current_database/$tableName"
        rm "./databases/$current_database/.$tableName"
        echo "Table dropped successfully."
    fi
;;

"selectData")
## prompt the user to choose a table and validate if  it exist
	read -p "Enter table name to select the data from: " tableName
	  if [ ! -f "./databases/$current_database/$tableName" ]; then
	    echo "Table does not exist."
	  else
## run the select data script
	. ./select.sh
	fi
;;

"insertRow")
    read -p "Enter table name to insert Row into: " tableName
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        echo "Table does not exist."
    elif [ ! -w "./databases/$current_database/$tableName" ]; then
        echo "You are not allowed to insert rows into this table."
    else
        . ./insert_data.sh
    fi
;;

"updateRow")
    read -p "Enter table name to update it's Row : " tableName
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        echo "Table does not exist."
    elif [ ! -w "./databases/$current_database/$tableName" ]; then
        echo "You are not allowed to update rows in this table."
    else
        . ./update_row.sh
    fi
;;

"deleteRow")
    read -p "Enter table name to delete Row from: " tableName
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        echo "Table does not exist."
    elif [ ! -w "./databases/$current_database/$tableName" ]; then
        echo "You are not allowed to delete rows from this table."
    else
        . ./delete_data.sh
    fi
;;

*)
    echo "Invalid option please select a valid option"
esac
REPLY=
done 
