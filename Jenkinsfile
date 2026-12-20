pipeline {

    agent any

    environment {
        EMAIL = "${env.NOTIFICATION_EMAIL ?: 'your-email@example.com'}"
    }

    stages {

        stage('Test'){

            steps {
                echo "Testing..."
                sh '''
                   cd sportify
                   yarn install
                   yarn test:e2e
                   '''
                archiveArtifacts "sportify/test/e2e-reports/"
            }

        }

        stage('Build'){

            steps {
                echo "Building..."
                sh "yarn --version"
                sh '''
                   cd sportify
                   yarn install
                   yarn build
                   cd ${WORKSPACE}
                   ls
                   '''
            }

        }

        stage('Notification'){

            steps {
                echo "Email Notification to ${EMAIL}"
                sh '''
                   cd scripts
                   chmod 775 *
                   ./email.sh
                '''
            }

        }

    }
}