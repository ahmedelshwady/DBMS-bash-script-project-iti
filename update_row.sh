#! /usr/bin/bash
shopt -s extglob

columnName=$(zenity --entry --title="Update Data" --text="Enter the column you want to use to identify the row:")

if [[ $? -ne 0 ]]; then
    return
fi

if [[ $columnName == $object_name ]]; then
    if [[ ! $(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -xF "$columnName") ]]; then
        zenity --error --text="Column does not exist in the table."
        return
    fi
else
    zenity --error --text="Invalid column name! Use only letters, numbers, _ and -."
    return
fi
columnIndex=$(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -nxF "$columnName" | cut -d ':' -f1 )
columntype=$(sed -n "${columnIndex}p" "./databases/$current_database/.$tableName" | cut -d ':' -f2)

rowValue=$(zenity --entry --title="Update Data" --text="Enter the value for the identified column:")

if [[ $? -ne 0 ]]; then
    return
fi

if [[ $columntype == "int" ]]; then
    while [[ $rowValue != $numbers ]];  do
        rowValue=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter an integer value for column $columnName:")

        if [[ $? -ne 0 ]]; then
            return
        fi
    done
elif [[ $columntype == "string" ]]; then
    while [[ $rowValue != $object_name ]]; do
        rowValue=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter a string value for column $columnName:")

        if [[ $? -ne 0 ]]; then
            return
        fi
    done
fi

searchResult=$(cut -d ',' -f"$columnIndex" "./databases/$current_database/$tableName" | grep -nxF "$rowValue" | cut -d ':' -f1)
if [[ $searchResult == "" ]]; then
    zenity --error --text="no Row matching was found."
    return
fi


updateColumn=$(zenity --entry --title="Update Data" --text="Which column do you want to update?")

if [[ $? -ne 0 ]]; then
    return
fi

if [[ $updateColumn == $object_name ]]; then
    if [[ ! $(cut -d ':' -f1 "./databases/$current_database/.$tableName" |grep -xF "$updateColumn") ]]; then
        zenity --error --text="Column does not exist in the table."
        return
    fi
else
    zenity --error --text="Invalid column name! Use only letters, numbers, _ and -."
    return
fi
updatecolumnIndex=$(cut -d ':' -f1 "./databases/$current_database/.$tableName" | grep -nxF "$updateColumn" | cut -d ':' -f1)
updatecolumntype=$(sed -n "${updatecolumnIndex}p" "./databases/$current_database/.$tableName" | cut -d ':' -f2 )


newValue=$(zenity --entry --title="Update Data" --text="Enter the new value for the column:")

if [[ $? -ne 0 ]]; then
    return
fi

if [[ $updatecolumntype == "int" ]]; then
    while [[ $newValue != $numbers ]];  do
        newValue=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter an integer value for column $updateColumn:")

        if [[ $? -ne 0 ]]; then
            return
        fi
    done
elif [[ $updatecolumntype == "string" ]]; then
    while [[ $newValue != $object_name ]]; do
        newValue=$(zenity --entry --title="Invalid Input" --text="Invalid input. Please enter a string value for column $updateColumn:")

        if [[ $? -ne 0 ]]; then
            return
        fi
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
        zenity --error --text="That value already exists in the primary key column. No rows were updated."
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

zenity --info --text="Row updated successfully."
