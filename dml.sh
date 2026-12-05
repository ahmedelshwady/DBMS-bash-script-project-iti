#! /usr/bin/bash
echo you are now inside $selectedDb database

select option in createTable show_tables dropTable selectData insertData updateData deleteData exit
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
;;

"selectData")
## prompt the user to choose a table and validate if  it exist
	while true; do
	 read -p "Enter table name to select the data from: " tableName
	  if [ ! -f "./databases/$current_database/$tableName" ]; then
	    echo "Table does not exist."
	  else
## run the select data script
	. ./select.sh
	fi
	done
;;

"insertData")
    read -p "Enter table name to insert data into: " tableName
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        echo "Table does not exist."
    else
        . ./insert_data.sh
    fi
;;

"updateData")
;;

"deleteData")
	read -p "Are you sure you want to delete? (y/n)? " y

	if [[ $y == "y" ]]; then
    		. ./delete_date.sh
	else
    		break
	fi
;;

*)
    echo "Invalid option please select a valid option"
esac
REPLY=
done 
