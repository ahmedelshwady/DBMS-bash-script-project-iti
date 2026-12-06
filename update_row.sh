#! /usr/bin/bash
shopt -s extglob

read -p "Enter the column you want to use to identify the row: " columnName
if [[ $columnName == $object_name ]]; then
    if [[ ! $(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -xF "$columnName") ]]; then
        echo "Column does not exist in the table."
        return
    fi
else
    echo "Invalid column name! Use only letters, numbers, _ and -."
    return
fi
columnIndex=$(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -nxF "$columnName" | cut -d ':' -f1 )
columntype=$(sed -n "${columnIndex}p" "./databases/$current_database/.$tableName" | cut -d ':' -f2)

read -p "Enter the value for the identified column: " rowValue
if [[ $columntype == "int" ]]; then
    while [[ $rowValue != $numbers ]];  do
        read -p "Invalid input. Please enter an integer value for column $columnName: " rowValue
    done
elif [[ $columntype == "string" ]]; then
    while [[ $rowValue != $object_name ]]; do
        read -p "Invalid input. Please enter a string value for column $columnName: " rowValue
    done
fi
searchResult=$(cut -d ',' -f"$columnIndex" "./databases/$current_database/$tableName" | grep -nxF "$rowValue" | cut -d ':' -f1)
if [[ $searchResult == "" ]]; then
    echo "no Row matching was found."
    return
fi


read -p "Which column do you want to update? " updateColumn
if [[ $updateColumn == $object_name ]]; then
    if [[ ! $(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -xF "$updateColumn") ]]; then
        echo "Column does not exist in the table."
        return
    fi
else
    echo "Invalid column name! Use only letters, numbers, _ and -."
    return
fi
updatecolumnIndex=$(cut -d ':' -f1 "./databases/$current_database/.$tableName" | grep -nxF "$updateColumn" | cut -d ':' -f1)
updatecolumntype=$(sed -n "${updatecolumnIndex}p" "./databases/$current_database/.$tableName" | cut -d ':' -f2 )


read -p "Enter the new value for the column: " newValue
if [[ $updatecolumntype == "int" ]]; then
    while [[ $newValue != $numbers ]];  do
        read -p "Invalid input. Please enter an integer value for column $updateColumn: " newValue
    done
elif [[ $updatecolumntype == "string" ]]; then
    while [[ $newValue != $object_name ]]; do
        read -p "Invalid input. Please enter a string value for column $updateColumn: " newValue
    done
fi

# A primary-key update must not collide with a key on any other row.
if [[ $(cut -d ':' -f3 "./databases/$current_database/.$tableName" | sed -n "${updatecolumnIndex}p") == "PK" ]]; then
    duplicate=$(awk -F ',' \
        -v searchCol="$columnIndex" \
        -v searchValue="$rowValue" \
        -v keyCol="$updatecolumnIndex" \
        -v keyValue="$newValue" '
        $searchCol == searchValue { targets++ }
        $keyCol == keyValue && $searchCol != searchValue { found=1 }
        END { exit !(found || targets > 1) }
    ' "./databases/$current_database/$tableName")
    if [[ $? -eq 0 ]]; then
        echo "That value already exists in the primary key column. No rows were updated."
        return
    fi
fi

touch "./databases/$current_database/temp_table"
awk -F ',' -v OFS=',' \
    -v searchCol="$columnIndex" \
    -v searchValue="$rowValue" \
    -v updateCol="$updatecolumnIndex" \
    -v newValue="$newValue" '
    $searchCol == searchValue {
        $updateCol = newValue
    }
    { print }
' "./databases/$current_database/$tableName" > "./databases/$current_database/temp_table"

cat "./databases/$current_database/temp_table" > "./databases/$current_database/$tableName"
rm "./databases/$current_database/temp_table"

