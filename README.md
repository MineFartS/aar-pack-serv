# aar-pack-serv

#### Jitpack alternative for advanced compilation of `.aar` module files

---

## Usage

1. Add Repository in `settings.gradle`:
   ```groovy
   dependencyResolutionManagement {
       repositories {
           google()
           mavenCentral()
           maven { url 'https://minefarts.github.io/aar-pack-serv/' }
       }
   }
   ```

2. Add Dependencies in `build.gradle`:
   ```groovy
   apply from: 'https://github.io'

    dependencies {
        implementation aarPackServ(
            repoUrl   : 'https://github.com',
            commitHash: 'a1b2c3d4e5f6',
            taskName  : ':my-lib:assembleRelease',
            artifactId: 'my-lib',
            aarFilter : '*-release.aar' // Optional
        )
    }
   ```

---

