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
    if [[ $( cut -d ':' -f 3 <<< "$column" ) == "PK" ]]; then
        pk_flag=1
    else
        pk_flag=0
    fi

    value=$(zenity --entry --title="Insert Data" --text="Enter value for column $colname of type $coltype:")

    if [[ $? -ne 0 ]]; then
        return
    fi

    if [[ $coltype == "int" ]]; then
        while [[ $value != $numbers ]];  do
            value=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter an integer value for column $colname:")

            if [[ $? -ne 0 ]]; then
                return
            fi
        done
    elif [[ $coltype == "string" ]]; then
    
	while [[ ! $value == +([a-zA-Z0-9_-]) || ! $value == *[a-zA-Z]* ]]; do
            value=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter a string value for column $colname:")

            if [[ $? -ne 0 ]]; then
                return
            fi
        done
    fi

    if [[ $pk_flag -eq 1 ]]; then

        while true ; do
            search_column=$(cut -d',' -f "$i" "./databases/$current_database/$tableName" | grep -xF "$value")
            if [[ $search_column == "" ]]; then
                break
            fi
            value=$(zenity --entry --title="Duplicate Primary Key" --text="Value already exists for primary key column $colname. Please enter a unique value:")

            if [[ $? -ne 0 ]]; then
                return
            fi

            if [[ $coltype == "int" ]]; then
                while [[ $value != $numbers ]];  do
                    value=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter an integer value for column $colname:")

                    if [[ $? -ne 0 ]]; then
                        return
                    fi
                done
            elif [[ $coltype == "string" ]]; then
                while [[ $value != $object_name ]]; do
                    value=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter a string value for column $colname:")

                    if [[ $? -ne 0 ]]; then
                        return
                    fi
                done
            fi
        done
    fi
    row_values+="$value,"
done 
row_values=$(echo "$row_values" | sed 's/.$//')
echo "$row_values" >> "./databases/$current_database/$tableName"

zenity --info --text="Data inserted successfully into $tableName."
