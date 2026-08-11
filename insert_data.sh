#! /bin/bash
if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# 1. Limpiar las tablas al inicio para evitar datos duplicados en cada intento
echo $($PSQL "TRUNCATE games, teams")

# 2. Leer el archivo CSV línea por línea separando por comas
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Omitir la primera línea que contiene los encabezados
  if [[ $YEAR != "year" ]]
  then
    # LOGICA PARA EL EQUIPO GANADOR (WINNER)
    # Buscar si el equipo ganador ya existe en la base de datos
    TEAM_ID_WINNER=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    # Si no se encuentra (la variable está vacía)
    if [[ -z $TEAM_ID_WINNER ]]
    then
      # Insertar el nuevo equipo ganador
      INSERT_WINNER_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      # Obtener el nuevo ID generado para usarlo más adelante si es necesario
      TEAM_ID_WINNER=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    fi

    # LOGICA PARA EL EQUIPO OPONENTE (OPPONENT)
    # Buscar si el equipo oponente ya existe en la base de datos
    TEAM_ID_OPPONENT=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    
    # Si no se encuentra (la variable está vacía)
    if [[ -z $TEAM_ID_OPPONENT ]]
    then
      # Insertar el nuevo equipo oponente
      INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      # Obtener el nuevo ID generado para usarlo más adelante si es necesario
      TEAM_ID_OPPONENT=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    fi

    # INSERCIÓN DE LOS DATOS DEL PARTIDO (GAMES)
    # Insertar la fila del partido usando las IDs obtenidas anteriormente
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $TEAM_ID_WINNER, $TEAM_ID_OPPONENT, $WINNER_GOALS, $OPPONENT_GOALS)")
  fi
done

