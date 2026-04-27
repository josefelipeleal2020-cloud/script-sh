#!/bin/bash
sudo -u mattermost mmctl user list --local

#Remplazar user.test1@nauron.es por el usuario correspondiente
sudo -u mattermost mmctl user delete user.test1@nauron.es --confirm --local

sudo -u mattermost mmctl team list --local

#Remplazar team por el equipo correspondiente
sudo -u mattermost mmctl channel list team --local

#Remplazar team y channel por el equipo y canal correspondientes
sudo -u mattermost mmctl channel delete "team:channel" --confirm --local
