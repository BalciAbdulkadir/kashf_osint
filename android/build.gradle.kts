allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    
    // MİMARIN YAMASI TAM OLARAK BURADA OLMALI (evaluationDependsOn'dan ÖNCE!)
    afterEvaluate {
        if (name == "isar_flutter_libs") {
            val androidExtension = extensions.findByName("android")
            if (androidExtension != null) {
                try {
                    val setNamespace = androidExtension.javaClass.getMethod("setNamespace", String::class.java)
                    setNamespace.invoke(androidExtension, "dev.isar.isar_flutter_libs")

                    // isar_flutter_libs compileSdk 30 ile geliyor; android:attr/lStar icin 31+ gerekli
                    val setCompileSdk = androidExtension.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType)
                    setCompileSdk.invoke(androidExtension, 36)
                } catch (e: Exception) {}
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}