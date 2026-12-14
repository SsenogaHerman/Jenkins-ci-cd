pipeline {
    agent any
    
    environment {
        tag = 1.0
    }

    stages {
        stage('Clone Repository') {
            steps {
                git branch: 'main', url: 'https://github.com/SsenogaHerman/Jenkins-ci-cd.git'
                
                echo "Clone successful !!!"
                
            }
        }
            stage('Build war') {
            steps {
                sh 'mvn clean package'
                echo "build complete"
            }
        }
        
        stage('Build container image') {
            steps {
                
                sh 'podman rmi -a -f'
                echo "podman registry cleared under user jenkins"
                
                sh 'podman build -t hello-trivy:${tag} .'
                sh 'podman tag hello-trivy:${tag} docker.io/username/hello-trivy:${tag}'
                echo "build successful"
                
            }
        }
        
        stage('Trivy Scan'){
            steps {
                sh '''
                curl -sSfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl -o html.tpl
                
                trivy image \
                --image-src podman \
                --podman-host /run/user/123/podman/podman.sock \
                --format template \
                 --template @html.tpl \
                -o report.html \
                localhost/hello-trivy:${tag}
                '''
                
                echo "Trivy scan complete !!!!"
            }
        }
        
        stage('Bump image tag') {
            steps {
                
                    sh """
                          echo "Tag variable is: ${tag}"

                         echo "File before update:"
                         cat tag-config.yml

                         sed -i -E 's/^(tag[[:space:]]*:[[:space:]]*)[0-9]+(\\.[0-9]+)*/\\1${tag}/' tag-config.yml

                         echo "File after update:"
                        cat tag-config.yml

                        git diff -- tag-config.yml
                    """
                
                
                sshagent(credentials: ['github-ssh']) {
            sh '''
                git config user.name "username"
                git config user.email "example@gmail.com"
               git remote set-url origin git@github.com:username/repo.git
                git add tag-config.yml
                git commit -m "Update tag version to ${tag}"

                git push origin HEAD:main
            '''
        }
              
         
          echo "tag pushed to git successfully"
                
            }
        }
        
        stage('Push to dockerhub'){
            steps {
                
                withCredentials([usernamePassword(credentialsId: 'docker-hub', passwordVariable: 'DOCKER_PASSWORD', usernameVariable: 'DOCKER_USER')]) {
                    sh '''
                     podman login docker.io --username ${DOCKER_USER} --password ${DOCKER_PASSWORD}
                    
                    podman push docker.io/username/hello-trivy:${tag}
                    '''
                    
                    }
                
                
                echo "================docker image push successfull======================="
            }
        }
        
        
        
    }
    
    post {
        
        success {
            emailext attachmentsPattern: 'report.html', body: 'The pipeline has run successfully. Find attached the trivy tool report ', subject: 'Hello-Trivy Pipeline', to: 'example@gmail.com'
        }
        
        cleanup {
            cleanWs()
        }
    }
}
