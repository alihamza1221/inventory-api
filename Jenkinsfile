pipeline {
  agent any

  options {
    disableConcurrentBuilds()
    timeout(time: 15, unit: 'MINUTES')
  }

  environment {
    IMAGE     = 'inventory-api'
    CONTAINER = 'inventory-api'
    APP_PORT  = '3000'
  }

  stages {
    stage('Install dependencies') {
      steps { sh 'npm ci' }
    }

    // A non-zero exit here fails the build, so Build and Deploy are skipped.
    stage('Test') {
      steps { sh 'npm test' }
    }

    stage('Build image') {
      steps { sh 'docker build -t "$IMAGE:$BUILD_NUMBER" -t "$IMAGE:latest" .' }
    }

    stage('Deploy container') {
      steps {
        sh '''
          docker rm -f "$CONTAINER" 2>/dev/null || true
          docker run -d --name "$CONTAINER" --restart unless-stopped \
            -p "$APP_PORT:3000" "$IMAGE:$BUILD_NUMBER"

          for i in $(seq 1 15); do
            if curl -fsS "http://localhost:$APP_PORT/health"; then
              echo " <- deployed build $BUILD_NUMBER is healthy"
              exit 0
            fi
            sleep 2
          done
          echo "Health check failed"
          docker logs "$CONTAINER"
          exit 1
        '''
      }
    }
  }

  post {
    success { echo 'Pipeline passed: container deployed.' }
    failure { echo 'Pipeline failed: any stage after the failure was skipped.' }
  }
}
