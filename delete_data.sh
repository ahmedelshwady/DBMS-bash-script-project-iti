#! /usr/bin/bash
shopt -s extglob

column_names_datatype=$(cut -d':' -f1,2 "./databases/$current_database/.$tableName")

echo "choose a column from $tableName table to filter by:"

read -p "Enter column name : " column_name

while true; do
    if [[ $column_name != +([a-zA-Z0-9_-]) ]]; then
        echo "invalid column name!"
        read -p "Enter column name : " column_name
    else
        if ! grep -q "^$column_name:" <<< "$column_names_datatype"  ; then
            echo "Column does not exist in the table."
            read -p "Enter column name : " column_name
        else
            break
        fi
    fi
done

datatype=$(grep -o "^$column_name:[^ ]*" <<< "$column_names_datatype" | cut -d':' -f2)

read -p "Enter value to filter by : " value
while true; do
    if [[ $datatype == "int" && $value != -+([0-9]) && $value != +([0-9]) ]]; then
        echo "Invalid value! Expected an integer."
        read -p "Enter value to filter by: " value
    elif [[ $datatype == "string" && $value != +([a-zA-Z]) ]]; then
        echo "Invalid value! Expected a string."
        read -p "Enter value to filter by: " value
    else
        break
    fi
done

field_number=$(grep -n "^$column_name:" "./databases/$current_database/.$tableName" | cut -d: -f1)

deleted_lines=$(grep -xn "^$value$" <(cut -d',' -f"$field_number" "./databases/$current_database/$tableName") | cut -d':' -f1)

if [[  $deleted_lines == "" ]]; then
    echo "No matching records found."
else
    while read -r line; do
        sed -i "${line}d" "./databases/$current_database/$tableName"
    done < <(sort -rn <<< "$deleted_lines")
fi