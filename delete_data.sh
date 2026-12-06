#! /usr/bin/bash
shopt -s extglob

column_names_datatype=$(cut -d':' -f1,2 "./databases/$current_database/.$tableName")

column_name=$(zenity --entry --title="Delete Data" --text="Choose a column from $tableName table to filter by:")

if [[ $? -ne 0 ]]; then
    return
fi

while true; do
    if [[ $column_name != $object_name ]]; then
	zenity --error --text="Invalid column name!"

	column_name=$(zenity --entry --title="Delete Data" --text="Enter column name:")

	if [[ $? -ne 0 ]]; then
	    return
	fi
    else
        if ! grep -q "^$column_name:" <<< "$column_names_datatype"  ; then

		zenity --error --text="Column does not exist in the table."

		column_name=$(zenity --entry --title="Delete Data" --text="Enter column name:")

		if [[ $? -ne 0 ]]; then
		    return
		fi
        else
            break
        fi
    fi
done

	datatype=$(grep -o "^$column_name:[^ ]*" <<< "$column_names_datatype" | cut -d':' -f2)

	value=$(zenity --entry --title="Delete Data" --text="Enter value to filter by:")

	if [[ $? -ne 0 ]]; then
	    return
	fi

while true; do
    if [[ $datatype == "int" && $value != $signed_numbers ]]; then
	zenity --error --text="Invalid value! Expected an integer."

	value=$(zenity --entry --title="Delete Data" --text="Enter value to filter by:")

	if [[ $? -ne 0 ]]; then
	    return
	fi

    elif [[ $datatype == "string" && ( $value != +([a-zA-Z0-9_-]) || ! $value == *[a-zA-Z]* ) ]]; then
	zenity --error --text="Invalid value! Expected a string containing at least one letter."

	value=$(zenity --entry --title="Delete Data" --text="Enter value to filter by:")

	if [[ $? -ne 0 ]]; then
	    return
	fi
	    else
		break
    fi
done

field_number=$(grep -n "^$column_name:" "./databases/$current_database/.$tableName" | cut -d: -f1)

deleted_lines=$(grep -xn "^$value$" <(cut -d',' -f"$field_number" "./databases/$current_database/$tableName") | cut -d':' -f1)

if [[  $deleted_lines == "" ]]; then
    zenity --info --text="No matching records found."
else
    while read -r line; do
        sed -i "${line}d" "./databases/$current_database/$tableName"
    done < <(sort -rn <<< "$deleted_lines")

    zenity --info --text="Data deleted successfully."
fi
