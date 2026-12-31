import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.example.flutter_auth_template.dev"
            resValue(type = "string", name = "app_name", value = "Flutter Auth Template Dev")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.example.flutter_auth_template"
            resValue(type = "string", name = "app_name", value = "Flutter Auth Template")
        }
    }

    buildFeatures.resValues = true
}