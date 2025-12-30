
echo "🔍 [pre-commit] Validating Dockerfile by building the image..."

DOCKER_IMAGE_NAME=temp-django-precommit-check

docker build -t $DOCKER_IMAGE_NAME . > /dev/null 2>&1

if [ $? -ne 0 ]; then
  echo ""
  echo "❌ [pre-commit] Docker build failed!"
  echo "   Possible reasons:"
  echo "   - Invalid Dockerfile syntax"
  echo "   - Missing dependencies"
  echo "   - Build context issues"
  echo ""
  echo "🔧 Fix the Dockerfile or related build issues before committing."
  exit 1
fi

docker image rm $DOCKER_IMAGE_NAME > /dev/null 2>&1

echo "✅ [pre-commit] Dockerfile build succeeded. Application appears structurally sound."
exit 0
!/bin/sh

echo "🔍 Building Docker image to validate Dockerfile..."

DOCKER_IMAGE_NAME=temp-django-check

docker build -t $DOCKER_IMAGE_NAME . > /dev/null

if [ $? -ne 0 ]; then
  echo "❌ Docker build failed. Fix Dockerfile or related issues before committing."
  exit 1
fi

docker image rm $DOCKER_IMAGE_NAME > /dev/null

echo "✅ Dockerfile build succeeded. Proceeding with commit."
exit 0