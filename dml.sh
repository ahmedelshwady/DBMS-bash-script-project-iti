#! /usr/bin/bash
echo you are now inside $selectedDb database

while true; do

    option=$(zenity --list  --title="you are now inside: $current_database database"    --text="Choose an option:"  --column="options" createTable show_tables dropTable selectData insertRow updateRow deleteRow exit)

    if [[ $? -ne 0 ]]; then
        break
    fi
  
case $option in


"exit")
    break
;;

"createTable")
    while true
    do
	tableName=$(zenity --entry --title="Create a table" --text="Enter table name:")

        if [[ $tableName == $object_name ]]; then
            break
        else
            echo "Invalid name! Use only letters, numbers, _ and -."
        fi
    done
    
    if [[ -e "./databases/$current_database/$tableName" || -e "./databases/$current_database/.$tableName" ]]; then
        echo "Table already exists."
    else
        touch "./databases/$current_database/$tableName" 
        touch "./databases/$current_database/.$tableName"
        . ./create_table.sh
    fi
;;

"show_tables")

    if [[ $(ls ./databases/$current_database) == "" ]]; then
        zenity --info --text="the database is empty"
    else
	    echo "Tables found: $(ls ./databases/$current_database)"
	    zenity --list --title="Database tables are:" --text="Tables in $current_database database:" --column="Table Name" $(ls ./databases/$current_database)
   fi
;;


"dropTable")
    tableName=$(zenity --list --title="Drop a table from the database" --text="Please select a table to be dropped:" --column="Table Name" $(ls ./databases/$current_database))

    if [[ $? -eq 0 ]]; then
        if [[ -f "./databases/$current_database/$tableName" && -w "./databases/$current_database/" ]]; then
            rm "./databases/$current_database/$tableName"
            rm "./databases/$current_database/.$tableName"
            zenity --info --text="$tableName table is dropped successfully"
        else
            zenity --error --text="Table does not exist."
        fi
    fi

;;

"selectData")
	
# prompt the user to choose a table and validate if  it exist
    tableName=$(zenity --list --title="Select Data" --text="Select a table:" --column="Table Name" $(ls ./databases/$current_database))

    if [[ $? -eq 0 ]]; then
        if [[ -f "./databases/$current_database/$tableName" ]]; then
        
            ## run the select data script
            . ./select.sh
        else
            zenity --error --text="Table does not exist."
        fi
    fi

;;	

"insertRow")
   
if [[ $? -eq 0 ]]; then

tableName=$(zenity --list --title="Insert Data" --text="Select a table to insert data into:" --column="Table Name" $(ls "./databases/$current_database"))

	    if [[ $? -eq 0 ]]; then
		if [ ! -f "./databases/$current_database/$tableName" ]; then
		    zenity --error --text="Table does not exist."
		else
		    . ./insert_data.sh
		fi
	    fi
fi    
    
;;

"updateRow")
tableName=$(zenity --list --title="Update Data" --text="Select a table to update its rows:" --column="Table Name" $(ls "./databases/$current_database"))

if [[ $? -eq 0 ]]; then
    if [ ! -f "./databases/$current_database/$tableName" ]; then
        zenity --error --text="Table does not exist."
    elif [ ! -w "./databases/$current_database/$tableName" ]; then
        zenity --error --text="You are not allowed to update rows in this table."
    else
        . ./update_row.sh
    fi
fi
;;

"deleteRow")
	y=$(zenity --question --title="Delete Data" --text="Are you sure you want to delete?" --ok-label="Yes" --cancel-label="No")

	if [[ $? -eq 0 ]]; then
	    . ./delete_data.sh
	else
	    break
	fi

	if [[ $y == "y" ]]; then
    		. ./delete_data.sh
	else
    		break
	fi
;;

*)
    echo "Invalid option please select a valid option"
esac
#REPLY=
done 
