#!/usr/bin/bash

server_loc="http://icarus.cs.weber.edu/~dweidman/CS3030/"

Usage()
{
    echo "**********************************************"
    echo "*                                            *"
    echo "*   Welcome to Jason Walker's Bash Final     *"
    echo "*                                            *"
    echo "*      Use -f <log file name> to grab a      *"
    echo "*            log file from Icarus            *"
    echo "*                                            *"
    echo "*    Use -y <year> to change the years in    *"
    echo "*       the date to the inputted year        *"
    echo "*                                            *"
    echo "*   The script will make log files for all   *"
    echo "*    lines where the file does not exist,    *"
    echo "*    file is forbidden, and a file for if    *"
    echo "*         the script was not found           *"
    echo "*                                            *"
    echo "*       Use -h to open this menu again       *"
    echo "*                                            *"
    echo "**********************************************"
}


GetFile()
{
    if [ -z $REMOTE_FILE ] || [ -z $YEAR ]; then
        echo "Filename or Year empty.  You said: Year = \"$YEAR\" and Filename = \"$REMOTE_FILE\""
        Usage
        exit 1
    elif [[ ! $YEAR =~ ^[0-9]{4}$ ]]; then
        echo "Year must be 4 digits.  You said: Year = \"$YEAR\""
        exit 1
    fi

  NEW_FILE_LOCATION="Log_files/"

  if [ -d "$NEW_FILE_LOCATION" ]; then
    echo "$NEW_FILE_LOCATION already exists. Overwriting."
  else
    echo "$NEW_FILE_LOCATION does not exist. Creating."
    mkdir -p $NEW_FILE_LOCATION
  fi

  NEW_FILE_NAME="Apache.log"

  LOCATION="${server_loc}/${REMOTE_FILE}"
  wget -O "$NEW_FILE_LOCATION/$NEW_FILE_NAME" \
  "$LOCATION" \
  -o download.log
  
  if [ $? -eq 0 ]; then
  ls -lh "$LOCAL_FILE" 2>/dev/null || echo "        File saved: $NEW_FILE_NAME"
  else
  echo ""
  echo "Error: Download failed (wget exit code $?)."
  echo "Possible causes:"
  echo "   - Wrong server URL or remote filename"
  echo "   - File does not exist on the server"
  echo "   - Network/permission/SSL issues"
  exit 1
  fi

  echo ""
  
}

UpdateYear()
{
    sed -i.bak "s/2005/$YEAR/" Log_files/Apache.log
    sed -i "s/2006/$YEAR/" Log_files/Apache.log
    #i know this isnt required but it was bugging me
    sed -i "s/script not found or unable to stat/script not found or unable to start/" Log_files/Apache.log
}

FileDoesNotExist()
{
    awk '/File does not exist/ {count[$NF, $1, $2, $3, $4, $5, $8]++} END {for (url in count) {split(url, parts, SUBSEP); print "Filename", parts[1], "was searched for by", "[" parts[7], count[url], "times on", parts[2], parts[3], parts[4], parts[5], parts[6]}}' Log_files/Apache.log > Log_files/File_Does_Not_Exist.log
}

HiddenByRule()
{
    awk '/Directory index forbidden by rule/ {count[$NF, $1, $2, $3, $4, $5, $8]++} END {for (url in count) {split(url, parts, SUBSEP); print "Filename", parts[1], "was forbidden to", "[" parts[7], count[url], "times on", parts[2], parts[3], parts[4], parts[5], parts[6]}}' Log_files/Apache.log.bak | sort -k6> Log_files/Hidden_By_Rule.log
}

ScriptNotFound()
{
    awk '/script not found or unable to stat/ {count[$NF, $1, $2, $3, $4, $5, $8]++} END {for (url in count) {split(url, parts, SUBSEP); print "Script not found:", parts[1], "and was searched by", "[" parts[7], count[url], "times"}}' Log_files/Apache.log.bak > Log_files/Script_Not_Found.log
}

while getopts ":f:y:h" opt; do
    case $opt in
        f)
            REMOTE_FILE="$OPTARG"
            ;;
        y)
            YEAR="$OPTARG"
            ;;
        h)
            Usage
            ;;
        \?)
            echo "Invalid Option: -$OPTARG" >&2
            Usage
            ;;
        :)
            echo "Option -$OPTARG requires an argument." >&2
            Usage
            ;;
    esac
done




GetFile
UpdateYear
FileDoesNotExist
HiddenByRule
ScriptNotFound