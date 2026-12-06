#! /usr/bin/bash
shopt -s extglob


while true
do

col_numb=$(zenity --entry --title="Create Table" --text="How many columns do you want to add to the table?")

if [[ $? -ne 0 ]]; then
    rm "./databases/$current_database/$tableName" "./databases/$current_database/.$tableName"
    return
fi

    if [[ $col_numb == $numbers && $col_numb -gt 0 ]]; then
        break
    fi

	zenity --error --text="Invalid number of columns!"
done

pk_flag=0

for (( i=1; i<=col_numb; i++ ))
do

    while true; do
	col_name=$(zenity --entry --title="Create Table" --text="Enter column $i name:")

if [[ $? -ne 0 ]]; then
    rm "./databases/$current_database/$tableName" "./databases/$current_database/.$tableName"
    return
fi

        if [[ $col_name == $object_name ]]; then
            if cut -d ':' -f1 "./databases/$current_database/.$tableName" | grep -Fxq -- "$col_name"; then
                zenity --error --text="Column name already exists. Please choose a different name."
            else
                break
            fi
        else
		zenity --error --text="Invalid name! Use only letters, numbers, _ and -."
        fi
    done
    
	col_type=$(zenity --list --title="Column Data Type" --text="Select column $i data type:" --column="Data Type" int string)

	if [[ $? -ne 0 ]]; then
	    rm "./databases/$current_database/$tableName" "./databases/$current_database/.$tableName"
	    return
	fi

    if [[ $col_type != "int" && $col_type != "string" ]]; then
        echo "Invalid data type!"
        ((i--))
        continue
    fi

    if [[ $pk_flag -eq 0 ]]; then
    
	pk_choice=$(zenity --list --title="Primary Key" --text="Do you want this column to be the primary key?" --column="Choice" y n)

	if [[ $? -ne 0 ]]; then
	    rm "./databases/$current_database/$tableName" "./databases/$current_database/.$tableName"
	    return
	fi
        
        if [[ $pk_choice == "y" ]]; then
            pk_flag=1
            echo "$col_name:$col_type:PK" >> "./databases/$current_database/.$tableName"
        elif [[ $pk_choice == "n" ]]; then
            echo "$col_name:$col_type" >> "./databases/$current_database/.$tableName"
        else
		zenity --error --text="Invalid choice!"
            ((i--))
            continue
        fi
    else
        echo "$col_name:$col_type" >> "./databases/$current_database/.$tableName"
    fi
done
	zenity --info --text="Table $tableName created successfully."
