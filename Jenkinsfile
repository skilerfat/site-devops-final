pipeline {
  agent { label 'terraform-cloudflare' }
  options {
    disableConcurrentBuilds()
    skipDefaultCheckout(true)
    timeout(time: 45, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '10'))
  }
  environment {
    TF_IN_AUTOMATION = 'true'
    TF_INPUT = 'false'
    CI = 'true'
    WRANGLER_SEND_METRICS = 'false'
  }
  stages {
    stage('Baixar codigo') {
      steps { checkout scm }
    }
    stage('Verificar ferramentas e arquivos') {
      steps {
        sh '''
          terraform version
          node --version
          npm --version
          test -f site/index.html
          test -f package-lock.json
          test -s /home/jenkins/tfstate/cloudflare/terraform.tfstate
        '''
      }
    }
    stage('Instalar dependencias') {
      steps { sh 'npm ci' }
    }
    stage('Validar HTML') {
      steps { sh './node_modules/.bin/htmlhint "site/**/*.html"' }
    }
    stage('Analise SonarQube') {
      steps {
        withSonarQubeEnv('sonarqube') {
          sh '''
            npx @sonar/scan \
              -Dsonar.projectKey=site-devops-final \
              -Dsonar.sources=site \
              -Dsonar.host.url="$SONAR_HOST_URL" \
              -Dsonar.token="$SONAR_AUTH_TOKEN"
          '''
        }
      }
    }
    stage('Quality Gate') {
      steps {
        timeout(time: 5, unit: 'MINUTES') {
          waitForQualityGate abortPipeline: true
        }
      }
    }
    stage('Validar Terraform') {
      steps {
        sh '''
          terraform fmt -check
          terraform init -input=false -lockfile=readonly
          terraform validate
        '''
      }
    }
    stage('Planejar') {
      steps {
        withCredentials([
          string(credentialsId: 'cloudflare-api-token',
                 variable: 'CLOUDFLARE_API_TOKEN'),
          string(credentialsId: 'cloudflare-account-id',
                 variable: 'TF_VAR_account_id')
        ]) {
          sh 'terraform plan -input=false -lock-timeout=60s -out=plano.tfplan'
        }
      }
    }
    stage('Aprovar infraestrutura e publicacao') {
      steps {
        timeout(time: 10, unit: 'MINUTES') {
          input message: 'Revise o plano no console. Aplicar e publicar?',
                ok: 'Aplicar e publicar'
        }
      }
    }
    stage('Aplicar infraestrutura') {
      steps {
        withCredentials([
          string(credentialsId: 'cloudflare-api-token',
                 variable: 'CLOUDFLARE_API_TOKEN'),
          string(credentialsId: 'cloudflare-account-id',
                 variable: 'TF_VAR_account_id')
        ]) {
          sh 'terraform apply -input=false -lock-timeout=60s plano.tfplan'
        }
      }
    }
    stage('Publicar site') {
      steps {
        withCredentials([
          string(credentialsId: 'cloudflare-api-token',
                 variable: 'CLOUDFLARE_API_TOKEN'),
          string(credentialsId: 'cloudflare-account-id',
                 variable: 'CLOUDFLARE_ACCOUNT_ID')
        ]) {
          sh '''
            PROJETO=$(terraform output -raw nome_projeto)
            BRANCH=$(terraform output -raw branch_producao)
            ./node_modules/.bin/wrangler pages deploy site \
              --project-name="$PROJETO" --branch="$BRANCH"
          '''
        }
      }
    }
    stage('Mostrar endereco') {
      steps {
        sh 'terraform output -raw url; printf "\\n"'
      }
    }
  }
  post {
    always { sh 'rm -f plano.tfplan' }
  }
}
