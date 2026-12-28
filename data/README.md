# Data

## Source

Kevin Hillstrom, *The MineThatData E-Mail Analytics And Data Mining Challenge*, MineThatData blog, 20 March 2008.

- Announcement and description: <https://blog.minethatdata.com/2008/03/minethatdata-e-mail-analytics-and-data.html>
- Original file: <http://www.minethatdata.com/Kevin_Hillstrom_MineThatData_E-MailAnalytics_DataMiningChallenge_2008.03.20.csv>

Downloaded from the original link. The data are Kevin Hillstrom's work and were published for the challenge. The announcement states no explicit licence. Please credit the source above when using them.

## Files

### `Kevin_Hillstrom_MineThatData_E-MailAnalytics_DataMiningChallenge_2008.03.20.csv`

The original dataset, unmodified and under its original name. It has 64,000 rows, one per customer who last purchased within twelve months. Customers were randomly assigned, one third each, to a men's merchandise e-mail, a women's merchandise e-mail or no e-mail. Results were tracked for the following two weeks.

SHA-256: `0e5893329d8b93cefecc571777672028290ab69865718020c78c7284f291aece`

| Column | Meaning |
|---|---|
| `recency` | Months since last purchase |
| `history_segment` | Category of dollars spent in the past year |
| `history` | Dollars spent in the past year |
| `mens` | 1 = purchased men's merchandise in the past year |
| `womens` | 1 = purchased women's merchandise in the past year |
| `zip_code` | Urban, suburban (spelled `Surburban` in the file) or rural |
| `newbie` | 1 = new customer in the past twelve months |
| `channel` | Channels purchased from in the past year |
| `segment` | Campaign received: `Mens E-Mail`, `Womens E-Mail` or `No E-Mail` |
| `visit` | 1 = visited the website in the following two weeks |
| `conversion` | 1 = purchased in the following two weeks |
| `spend` | Dollars spent in the following two weeks |

### `counts.csv`

The two rows read by `main_script.R`. They are the number of customers and the sum of `conversion` for two of the three groups in the original file. The men's e-mail group is not used.

| `group` | `segment` in the original | `customers` | `purchasers` |
|---|---|---:|---:|
| `womens_email` | `Womens E-Mail` | 21,387 | 189 |
| `no_email` | `No E-Mail` | 21,306 | 122 |

To check these counts in R from the repository root:

```r
d <- read.csv("data/Kevin_Hillstrom_MineThatData_E-MailAnalytics_DataMiningChallenge_2008.03.20.csv")
aggregate(conversion ~ segment, d, function(x) c(customers = length(x), purchasers = sum(x)))
```
