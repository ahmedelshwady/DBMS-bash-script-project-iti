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
;;

*)
    echo "Invalid option please select a valid option"
esac
REPLY=
done 