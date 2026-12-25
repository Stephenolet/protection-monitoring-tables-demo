# Fictional protection monitoring records for the table-building demo.
# Each row is one monitoring entry (an incident, concern or service gap) logged by
# a monitor. No entry describes a real person, place or event.

make_monitoring_records <- function(n = 320, seed = 41) {
  set.seed(seed)
  concern <- sample(c("Family separation", "Lack of documentation", "Denial of resources", "Psychosocial distress",
                      "Child labour", "Physical assault", "Exclusion of persons with disabilities",
                      "Threats or intimidation", "Early marriage risk", "Movement restrictions"),
                    n, TRUE, prob = c(10, 16, 12, 14, 8, 7, 9, 8, 6, 10))
  location <- sample(paste("Location", LETTERS[1:6]), n, TRUE)
  date <- as.Date("2026-01-05") + sample(0:55, n, TRUE)
  monitor <- sample(sprintf("Monitor %02d", 1:6), n, TRUE)
  women <- rpois(n, 1.1); men <- rpois(n, 0.8); girls <- rpois(n, 0.9); boys <- rpois(n, 0.9)
  disability <- rbinom(n, 1, 0.14)
  referred <- rbinom(n, 1, 0.62)
  service <- ifelse(referred == 1, sample(c("Case management", "Legal aid", "Health", "Psychosocial support",
                                            "Shelter", "Community structures"), n, TRUE), "Not referred")
  response <- sample(c("Resolved", "Ongoing follow-up", "Referred, awaiting feedback", "No action possible"),
                     n, TRUE, prob = c(30, 35, 25, 10))
  risk_level <- sample(c("Low", "Medium", "High"), n, TRUE, prob = c(35, 45, 20))
  counts_as_indicator <- ifelse(runif(n) < 0.8, "Yes", "No")
  data.frame(record_id = sprintf("PM%04d", seq_len(n)), date, location, monitor, concern, risk_level,
             women, men, girls, boys, disability_involved = disability, referred, service, response,
             counts_as_indicator, stringsAsFactors = FALSE)
}
