$ErrorActionPreference = "Stop"

# Extract Owner and Repo from URL
$null = $env:REPO_URL -match 'github\.com/([^/]+)/([^/]+?)(?:\.git|/)?$'
$REPO_OWNER = $Matches[1]
$REPO_NAME  = $Matches[2]

$DST = "maven-repo/com/github/$REPO_OWNER/$REPO_NAME/$env:ARTIFACT_ID/$env:COMMIT_HASH"
$DST_NAME = "$DST/$env:ARTIFACT_ID-$env:COMMIT_HASH"
New-Item -Path $DST -ItemType Directory -Force | Out-Null

$SRC = 'target-repo'
git clone $env:REPO_URL $SRC
git -C $SRC checkout $env:COMMIT_HASH

chmod +x "$SRC/gradlew"
& "$SRC/gradlew" -p $SRC $env:TASK_NAME

# Copy the built AAR
Get-ChildItem `
    -Path $SRC `
    -Filter $env:AAR_FILTER `
    -Recurse `
    | Select-Object -First 1 `
    | Copy-Item -Dest "$DST_NAME.aar" -Force

# Generate minimal POM file required by Gradle
@"
<project
    xmlns="http://maven.apache.org/POM/4.0.0"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd"
>
  <modelVersion>4.0.0</modelVersion>
  <groupId>com.github.$REPO_OWNER.$REPO_NAME</groupId>
  <artifactId>$env:ARTIFACT_ID</artifactId>
  <version>$($env:COMMIT_HASH)</version>
  <packaging>aar</packaging>
</project>
"@ | Set-Content "$DST_NAME.pom" -Encoding UTF8

