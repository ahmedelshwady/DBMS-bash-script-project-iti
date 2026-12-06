#! /usr/bin/bash
shopt -s extglob
. ./validation.sh

if [ -e /home/$USER/iti/bash_script/project ]
then
    cd /home/$USER/iti/bash_script/project
    echo "DBMS is ready"

else
    mkdir /home/$USER/iti/bash_script/project
    cd /home/$USER/iti/bash_script/project
    echo "DBMS is ready"
fi

if [ ! -e /home/$USER/iti/bash_script/project/databases ]
then
    mkdir /home/$USER/iti/bash_script/project/databases
fi

while true
do
    option=$(zenity --list \
        --title="Bash DBMS Main Menu" \
        --text="Choose an option:" \
        --column="options" \
        createDB show_databases selectDB dropDB renameDB exit)

    if [[ $? -ne 0 ]]; then
        break
    fi
    
#select option in createDB show_databases selectDB dropDB renameDB exit
#do
current_database=""

case $option in 


"exit")
    break
;;
"createDB")
 
    dbName=$(zenity --entry --title="Create Database" --text="Please enter database name:")

    if [[ $? -eq 0 ]]; then
        while true
        do
            if [[ $dbName == $object_name ]]; then
                break
            else
                zenity --error --text="Invalid name! Use only letters, numbers, _."
                dbName=$(zenity --entry --title="Create Database" --text="Please enter database name:")

                if [[ $? -ne 0 ]]; then
                    break
                fi
            fi
        done

        if [[ -n $dbName && $dbName == +([a-zA-Z0-9_-]) ]]; then
            if [[ -e "./databases/$dbName" ]]; then
                zenity --error --text="Database already exists!"
            else
                mkdir "./databases/$dbName"
                zenity --info --text="Database created successfully!"
            fi
        fi
    fi
;;

"selectDB")
   

	
  selectedDb=$(zenity --list --title="Select Database" --text="Please select a database:" --column="Database Name" $(ls ./databases/))

    if [[ $? -ne 0 ]]; then
        break
    fi

    if [[ -e ./databases/$selectedDb && -r ./databases/$selectedDb && -d ./databases/$selectedDb ]]
    then
        current_database=$selectedDb
        zenity --info --text="$selectedDb Database is selected"

        . ./dml.sh

    else
        zenity --error --text="Database is not exist"
    fi

    
;;
"show_databases")
    if [[ -d ./databases && -r ./databases && -x ./databases ]]
    then
        if [[ $(ls ./databases/) == "" ]]
        then
        	zenity --info --text="No databases found."
        else
		zenity --list --title="Databases" --text="Databases are:" --column="Database Name" $(ls ./databases/)

        fi
    else
        echo "You don't have permission to read databases."
    fi
;;
"dropDB")
 
    dropDb=$(zenity --list --title="Drop Database" --text="Please Enter Database name:" --column="Database Name" $(ls ./databases/))
    
    if [[ $? -eq 0 ]]; then
	    if [[ -e ./databases/$dropDb && -w ./databases/$dropDb ]]; then
		rm -rf ./databases/$dropDb
            	zenity --info --text="$dropDb Database is dropped successfully"

	    else 
            	zenity --error --text="Database is not exist or you can't drop it"
	    fi
    fi
;;

"renameDB")

    oldDb=$(zenity --list --title="Rename Database" --text="Please Enter Database name:" --column="Database Name" $(ls ./databases/))

    if [[ $? -eq 0 ]]; then

	    if [[ -e ./databases/$oldDb && -w ./databases/$oldDb ]]; then
	    
		while true; do
		
                newDb=$(zenity --entry --title="Rename Database" --text="Please Enter new Database name:")
                	
                if [[ $? -ne 0 ]]; then
                    break
                fi

		    if [[ $newDb == $object_name ]]; then
		        break
		    else
                    	zenity --error --text="Invalid name! Use only letters, numbers, _ and -."

		    fi
		done
		
	    mv ./databases/$oldDb ./databases/$newDb
            	zenity --info --text="$oldDb Database is renamed to $newDb successfully"

	    else
            	zenity --error --text="Database is not exist or you can't rename it"
	    fi
    fi
;;

*)
	zenity --error --text="Invalid option please select a valid option" 
;;

esac
#REPLY=
done
