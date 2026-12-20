ls
echo "Installing Mail Utils..."
apt-get install mailutils
echo "Mail Utils installed"
echo "Sending email from Jenkins container" 
mail -s "Jenkins Email" $EMAIL
