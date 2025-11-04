#!/bin/bash
#Define PSQL variable
PSQL="psql --username=freecodecamp --dbname=number_guess --tuples-only -t --no-align -c"
#Generate random number
RANDOM_NUMBER=$((RANDOM % 1000 + 1))
#Define guess count variable
GUESS_COUNT=0
#Create number guessing game function
NUMBER_GUESS(){
  #Check for argument, and prompt the user to guess the secret number, and read their input
  if [[ $1 ]]
  then
    echo -e "\n$1"
  else
    echo "Guess the secret number between 1 and 1000:"
  fi
  read USER_GUESS
  #Compare input to random number -- if not an integer, tell them to guess again with an integer, add to guess count
  if [[ ! $USER_GUESS =~ ^-?[0-9]+$ ]]
  then
    GUESS_COUNT=$((GUESS_COUNT+=1))
    NUMBER_GUESS "That is not an integer, guess again:"
  #else if greater than random number, tell user the random number is lower, add to guess count
  elif [[ $USER_GUESS -gt $RANDOM_NUMBER ]]
  then
    GUESS_COUNT=$((GUESS_COUNT+=1))
    NUMBER_GUESS "It's lower than that, guess again:"
  #else if less than random number, tell user the random number is higher, add to guess count
  elif [[ $USER_GUESS -lt $RANDOM_NUMBER ]]
  then
    GUESS_COUNT=$((GUESS_COUNT+=1))
    NUMBER_GUESS "It's higher than that, guess again:"
  #else add to guess count, congratulate user for guessing correct number
  else
    GUESS_COUNT=$((GUESS_COUNT+=1))
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $RANDOM_NUMBER. Nice job!"
  fi
}

#Ask for username
echo "Enter your username:"
read USERNAME_INPUT
#Check if username exists in the database
USER_INFO=$($PSQL "SELECT username, games_played, best_game FROM user_info WHERE username='$USERNAME_INPUT'")
#If in the database, welcome user back and print their info
if [[ $USER_INFO ]]
then
  USERNAME=$($PSQL "SELECT username FROM user_info WHERE username='$USERNAME_INPUT'")
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM user_info WHERE username='$USERNAME_INPUT'")
  BEST_GAME=$($PSQL "SELECT best_game FROM user_info WHERE username='$USERNAME_INPUT'")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  #Run the game
  NUMBER_GUESS
    #Check if this game is better than best game
    if [[ $GUESS_COUNT -lt $BEST_GAME ]]
    then
      #Update best game
      BEST_GAME=$GUESS_COUNT
    fi
    #Update games played
    GAMES_PLAYED=$((GAMES_PLAYED+=1))
    #Update info into database
    UPDATE_RESULT=$($PSQL "UPDATE user_info SET games_played=$GAMES_PLAYED, best_game=$BEST_GAME WHERE username='$USERNAME_INPUT'")
#else, welcome user for their first game
else
  echo "Welcome, $USERNAME_INPUT! It looks like this is your first time here."
  NUMBER_GUESS
  #Set games played to 1, and set this game as their best
  GAMES_PLAYED=1
  BEST_GAME=$GUESS_COUNT
  INSERT_INTO_RESULT=$($PSQL "INSERT INTO user_info(username, games_played, best_game) VALUES('$USERNAME_INPUT', $GAMES_PLAYED, $BEST_GAME)")
fi
