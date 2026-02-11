#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

INSERT_DATA() {
    modified_name=$(echo "$1" | sed "s/'/''/g")
    $PSQL "INSERT INTO teams(name) VALUES('$modified_name')"
}

# READ CSV
while IFS=',' read -r winner opponent
do
    # clean spaces 
    winner=$(echo "$winner" | tr -d '\r' | xargs)
    opponent=$(echo "$opponent" | tr -d '\r' | xargs)
    
    # verify and insert winner
    if [ -n "$winner" ]; then
        exist_winner=$($PSQL "SELECT team_id FROM teams WHERE name = '$winner'")
        if [ -z "$exist_winner" ]; then
            INSERT_DATA "$winner" 
            echo "Inserted: $winner"
        fi
    fi
    
    # Verify and insert opponent
    if [ -n "$opponent" ]; then
        exist_opponent=$($PSQL "SELECT team_id FROM teams WHERE name = '$opponent'")
        if [ -z "$exist_opponent" ]; then
            INSERT_DATA "$opponent" 
            echo "Inserted: $opponent"
        fi
    fi
    
done < <(cut -d',' -f3,4 games.csv | tail -n +2)

INSERT_GAMES(){
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($1,'$2', $3, $4, $5, $6)"
}

# READ CSV
while IFS=',' read -r year round winner opponent winner_goals opponent_goals
do
    # clean spaces 
    year=$(echo "$year" | tr -d '\r' | xargs)
    round=$(echo "$round" | tr -d '\r' | xargs)
    winner=$(echo "$winner" | tr -d '\r' | xargs)
    opponent=$(echo "$opponent" | tr -d '\r' | xargs)
    winner_goals=$(echo "$winner_goals" | tr -d '\r' | xargs)
    opponent_goals=$(echo "$opponent_goals" | tr -d '\r' | xargs)
    
    # Take IDs
    if [ -n "$winner" ]; then
        winner_id=$($PSQL "SELECT team_id FROM teams WHERE name = '$winner'")
    fi
    
    if [ -n "$opponent" ]; then
        opponent_id=$($PSQL "SELECT team_id FROM teams WHERE name = '$opponent'")
    fi

    # INSERT
    INSERT_GAMES "$year" "$round" "$winner_id" "$opponent_id" "$winner_goals" "$opponent_goals"
    
done < <(cut -d',' -f1-6 games.csv | tail -n +2)