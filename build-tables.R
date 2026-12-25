# Protection monitoring publication tables, synthetic demo.
# Run from this folder: Rscript build-tables.R
# Base R only. Writes CSV tables, a Markdown report and two figures to outputs/.

source("R/generate-synthetic-data.R")
dir.create("data", showWarnings = FALSE); dir.create("outputs", showWarnings = FALSE)
path <- "data/synthetic-protection-records.csv"
if (!file.exists(path)) write.csv(make_monitoring_records(), path, row.names = FALSE)
pm <- read.csv(path, stringsAsFactors = FALSE)
pm$date <- as.Date(pm$date)
pm$individuals <- with(pm, women + men + girls + boys)
q <- pm[pm$counts_as_indicator == "Yes", ]
pct <- function(x, d) round(100 * x / d, 1)

t1 <- data.frame(
  measure = c("Records logged", "Records counted for indicators", "Locations covered", "Monitors reporting",
              "Reporting period"),
  value = c(nrow(pm), nrow(q), length(unique(pm$location)), length(unique(pm$monitor)),
            paste(format(min(pm$date)), "to", format(max(pm$date)))))

t2 <- data.frame(
  indicator = c("Individuals affected", "Records involving a person with a disability", "Records referred to a service",
                "High-risk records", "High-risk records referred", "Records resolved"),
  value = c(sum(q$individuals), sum(q$disability_involved), sum(q$referred), sum(q$risk_level == "High"),
            sum(q$risk_level == "High" & q$referred == 1), sum(q$response == "Resolved")),
  percent_of_records = c(NA, pct(sum(q$disability_involved), nrow(q)), pct(sum(q$referred), nrow(q)),
                         pct(sum(q$risk_level == "High"), nrow(q)),
                         pct(sum(q$risk_level == "High" & q$referred == 1), sum(q$risk_level == "High")),
                         pct(sum(q$response == "Resolved"), nrow(q))))

ct <- sort(table(q$concern), decreasing = TRUE)
t3 <- data.frame(concern = names(ct), records = as.integer(ct), percent = pct(as.integer(ct), nrow(q)))

t4 <- aggregate(cbind(women, men, girls, boys, individuals) ~ concern, data = q, FUN = sum)
t4 <- t4[order(-t4$individuals), ]

t5 <- as.data.frame.matrix(table(q$risk_level, q$response))
t5 <- cbind(risk_level = rownames(t5), t5)[c("High", "Medium", "Low"), ]

sv <- q[q$referred == 1, ]
t6 <- data.frame(table(service = sv$service)); t6$percent <- pct(t6$Freq, nrow(sv))
names(t6)[2] <- "referrals"; t6 <- t6[order(-t6$referrals), ]

t7 <- do.call(rbind, lapply(split(q, q$location), function(d) data.frame(
  location = d$location[1], records = nrow(d), individuals = sum(d$individuals),
  high_risk = sum(d$risk_level == "High"), referred_pct = pct(sum(d$referred), nrow(d)))))

tables <- list(
  "Table 1. Monitoring coverage" = t1, "Table 2. Key protection monitoring indicators" = t2,
  "Table 3. Types of protection concern" = t3, "Table 4. Individuals affected by sex and age group" = t4,
  "Table 5. Risk level and response status" = t5, "Table 6. Referrals by service" = t6,
  "Table 7. Summary by location" = t7)
for (i in seq_along(tables)) write.csv(tables[[i]], sprintf("outputs/table%d.csv", i), row.names = FALSE)

# Markdown report that can be opened on GitHub or converted with any Markdown tool.
md_table <- function(df) {
  df[is.na(df)] <- ""
  c(paste("|", paste(names(df), collapse = " | "), "|"), paste("|", paste(rep("---", ncol(df)), collapse = " | "), "|"),
    apply(df, 1, function(r) paste("|", paste(trimws(r), collapse = " | "), "|")))
}
lines <- c("# Protection monitoring tables (synthetic demo)", "",
           "All records are fictional. Tables count records marked for indicator reporting.", "")
for (nm in names(tables)) lines <- c(lines, paste("##", nm), "", md_table(tables[[nm]]), "")
lines <- c(lines, "![Concern types](figure1-concern-types.png)", "", "![Records by week](figure2-records-by-week.png)")
writeLines(lines, "outputs/protection-monitoring-tables.md")

png("outputs/figure1-concern-types.png", width = 1200, height = 750, res = 130)
par(mar = c(4, 17, 2, 1))
barplot(rev(as.integer(ct)), names.arg = rev(names(ct)), horiz = TRUE, las = 1, cex.names = 0.75,
        col = "#58a29a", border = NA, xlab = "Records", main = "Synthetic demo: concern types")
invisible(dev.off())

wk <- table(format(q$date, "%G-W%V"))
png("outputs/figure2-records-by-week.png", width = 1200, height = 650, res = 130)
plot(seq_along(wk), as.integer(wk), type = "b", pch = 19, col = "#176b67", xaxt = "n",
     xlab = "ISO week", ylab = "Records", main = "Synthetic demo: records by week")
axis(1, at = seq_along(wk), labels = names(wk), cex.axis = 0.7, las = 2)
invisible(dev.off())
cat("Tables written to outputs/\n")
