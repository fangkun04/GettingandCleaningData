list.files("UCI HAR Dataset")
features <- read.table("UCI HAR Dataset/features.txt", stringsAsFactors = FALSE)
activity_labels <- read.table("UCI HAR Dataset/activity_labels.txt", stringsAsFactors = FALSE)
x_train <- read.table("UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("UCI HAR Dataset/train/y_train.txt")
subject_train <- read.table("UCI HAR Dataset/train/subject_train.txt")
x_test <- read.table("UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("UCI HAR Dataset/test/y_test.txt")
subject_test <- read.table("UCI HAR Dataset/test/subject_test.txt")

X <- rbind(x_train, x_test)
Y <- rbind(y_train, y_test)
Subject <- rbind(subject_train, subject_test)
colnames(X) <- features$V2
allData <- cbind(Subject, Y, X)
names(allData)[1:2] <- c("subject", "activity")

library(dplyr)
ExtractedData <- allData %>%
    select(subject, activity, matches("mean\\(\\)|std\\(\\)"))

ExtractedData$activity <- factor(ExtractedData$activity,
levels = activity_labels$V1, labels = activity_labels$V2)

names(ExtractedData) <- gsub("^t", "Time", names(ExtractedData))
names(ExtractedData) <- gsub("^f", "Frequency", names(ExtractedData))
names(ExtractedData) <- gsub("Acc", "Accelerometer", names(ExtractedData))
names(ExtractedData) <- gsub("Gyro", "Gyroscope", names(ExtractedData))
names(ExtractedData) <- gsub("Mag", "Magnitude", names(ExtractedData))
names(ExtractedData) <- gsub("BodyBody", "Body", names(ExtractedData))

tidyData <- ExtractedData %>%
     group_by(subject, activity) %>%
    summarise(across(everything(), mean), .groups = "drop_last")

write.table(tidyData, "tidydata.txt",row.names = FALSE)