#! /usr/bin/bash
shopt -s extglob

colnumb=$(wc -l < "./databases/$current_database/.$tableName")

row_values=""
for (( i=1; i<=colnumb; i++ ))
do
    column=$(sed -n "$i p" "./databases/$current_database/.$tableName")
    colname=$(cut -d ':' -f 1 <<< "$column")
    coltype=$(cut -d ':' -f 2 <<< "$column")
    declare -i pk_flag 
    if [[ $( cut -d ':' -f 3 <<< "$column" ) == "pk" ]]; then
        pk_flag=1
    else
        pk_flag=0
    fi
    read -p "Enter value for column $colname of type $coltype: " value

    if [[ $coltype == "int" ]]; then
        while [[ $value != +([0-9]) ]];  do
            read -p "Invalid input. Please enter an integer value for column $colname: " value
        done
    elif [[ $coltype == "string" ]]; then
        while [[ $value != +([a-zA-Z0-9_-]) ]]; do
            read -p "Invalid input. Please enter a string value for column $colname: " value
        done
    fi
    if [[ $pk_flag -eq 1 ]]; then
        
        while true ; do
            search_column=$(cut -d ',' -f "$i" "./databases/$current_database/$tableName" | grep -xF  "$value")
            if [[ $search_column == "" ]]; then
                break
            fi
            read -p "Value already exists for primary key column $colname. Please enter a unique value: " value
        done
    fi
    row_values+="$value,"
done 
row_values=$(echo "$row_values" | sed 's/.$//')
echo "$row_values" >> "./databases/$current_database/$tableName"