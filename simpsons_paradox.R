# Simpson's Paradox: Male vs. Female Driver Crash Involvement
# Source: IIHS / FARS. Extraction, cleaning, analysis and visualization.
# Run from the project directory in RStudio. Existing raw snapshot is reused.
packages <- c('rvest', 'readr', 'ggplot2')
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly=TRUE)]
if (length(missing)) install.packages(missing, repos='https://cloud.r-project.org')
library(rvest)
library(readr)
library(ggplot2)
url <- 'https://www.iihs.org/research-areas/fatality-statistics/detail/males-and-females'
raw <- file.path('data','raw')
out <- file.path('data','processed')
fig <- 'figures'
for (p in c(raw,out,fig)) dir.create(p, recursive=TRUE, showWarnings=FALSE)

# Phase 1: Extract and preserve source (set TRUE to refresh).
refresh <- FALSE
snapshot <- file.path(raw,'iihs_tables.rds')
if (refresh || !file.exists(snapshot)) {
  webpage <- read_html(url)
  xml2::write_html(webpage, file.path(raw,'iihs_source.html'))
  nodes <- html_elements(webpage,'table')
  if (!length(nodes)) stop('No HTML tables found.')
  tables <- html_table(nodes, header=FALSE, trim=TRUE, convert=FALSE)
  saveRDS(tables,snapshot)
  writeLines(c(paste('Source:',url),paste('Retrieved (UTC):',format(Sys.time(),tz='UTC',usetz=TRUE))),file.path(raw,'source_metadata.txt'))
} else tables <- readRDS(snapshot)
manifest <- data.frame(table=seq_along(tables),caption=vapply(tables,function(t) as.character(t[[1]][1]),character(1)),rows=vapply(tables,nrow,integer(1)),columns=vapply(tables,ncol,integer(1)),file=sprintf('iihs_table_%02d.csv',seq_along(tables)))
for(i in seq_along(tables)) write_csv(tables[[i]],file.path(raw,manifest$file[i]),na='',col_names=FALSE)
write_csv(manifest,file.path(raw,'table_manifest.csv'))
print(manifest)

# Phase 2: Identify tables by title, not position.
get_table <- function(pattern) {
  idx <- grep(pattern,manifest$caption,ignore.case=TRUE)
  if(length(idx)!=1L) stop(paste('Expected exactly one table:',pattern))
  t <- tables[[idx]]
  if(ncol(t)!=10L || !identical(as.character(t[[2]][2]),'Male') || !identical(as.character(t[[5]][2]),'Female')) stop('Unexpected table layout; inspect raw data.')
  t
}
num <- function(x) parse_number(as.character(x),locale=locale(grouping_mark=','))
clean <- function(t, numerator_first, scale, metric) {
  keep <- grepl('^[0-9]+[–-][0-9]+$|^[≥\\u2265][0-9]+$|^Total\\*?$',trimws(t[[1]]))
  t <- t[keep,]
  group <- sub('^Total\\*?$','Overall',trimws(t[[1]]))
  make <- function(sex, offset) {
    a <- num(t[[2+offset]]); b <- num(t[[3+offset]])
    n <- if(numerator_first) a else b
    d <- if(numerator_first) b else a
    data.frame(age=group,sex=sex,numerator=n,denominator=d,rate=n/d*scale,published_rate=num(t[[4+offset]]),metric=metric)
  }
  z <- rbind(make('Male',0),make('Female',3))
  if(any(!is.finite(z$rate)) || any(z$denominator<=0) || any(z$numerator<0) || sum(z$age=='Overall')!=2L || anyDuplicated(z[c('age','sex')])) stop('Invalid data or missing totals.')
  tolerance <- if(scale==100) 0.51 else 0.051
  if(any(abs(z$rate-z$published_rate)>tolerance,na.rm=TRUE)) warning('Calculated rates differ from published rounding; inspect data.')
  z
}
crash <- clean(get_table('^Passenger vehicle fatal crash rates per 100 million miles'),TRUE,1e8,'Fatal crash involvements per 100 million miles')
deaths <- clean(get_table('^Passenger vehicle occupant deaths per 100,000 people by age'),FALSE,1e5,'Occupant deaths per 100,000 people')
speed <- clean(get_table('coded as speeding by age'),FALSE,100,'Percent of fatal crash involvements coded as speeding')

# Phase 3: Compare aggregate and age-specific rates.
# Strict reversal: all subgroup differences oppose the aggregate difference.
# Use matched known-age totals for the formal test; published totals may include unknown ages.
analyze <- function(z,scale,name) {
  write_csv(z,file.path(out,paste0(name,'_clean.csv')))
  m <- z[z$sex=='Male',]; f <- z[z$sex=='Female',]
  cmp <- merge(m[c('age','rate')],f[c('age','rate')],by='age',suffixes=c('_male','_female'),sort=FALSE)
  cmp$difference <- cmp$rate_male-cmp$rate_female
  sub <- z[z$age!='Overall',]
  known <- aggregate(cbind(numerator,denominator)~sex,sub,sum)
  known$rate <- known$numerator/known$denominator*scale
  delta <- known$rate[known$sex=='Male']-known$rate[known$sex=='Female']
  differences <- cmp$difference[cmp$age!='Overall']
  strict <- (delta>0 && all(differences<0)) || (delta<0 && all(differences>0))
  # Direct standardization: common weights from pooled subgroup denominators.
  weights <- aggregate(denominator~age,sub,sum)
  weights$weight <- weights$denominator/sum(weights$denominator)
  adj <- merge(sub,weights[c('age','weight')],by='age')
  adj$weighted_rate <- adj$rate*adj$weight
  standardized <- aggregate(weighted_rate~sex,adj,sum)
  write_csv(cmp,file.path(out,paste0(name,'_comparison.csv')))
  write_csv(known,file.path(out,paste0(name,'_known_age_totals.csv')))
  write_csv(standardized,file.path(out,paste0(name,'_standardized.csv')))
  cat('\n====',name,'====\n'); print(cmp); print(known); print(standardized)
  cat('Strict Simpson reversal:',strict,'\n')
  z$age <- factor(z$age,levels=unique(z$age))
  p <- ggplot(z,aes(age,rate,fill=sex))+geom_col(position='dodge')+labs(title=name,x='Age group',y=unique(z$metric),fill='Sex',caption='Source: IIHS / FARS. Overall is the published total.')+theme_minimal()+theme(axis.text.x=element_text(angle=45,hjust=1))
  ggsave(file.path(fig,paste0(name,'.png')),p,width=10,height=6,dpi=300)
  print(p)
  data.frame(dataset=name,strict_simpsons_paradox=strict,known_age_difference=delta,published_difference=cmp$difference[cmp$age=='Overall'],opposing_subgroups=sum(sign(differences)==-sign(delta) & differences!=0))
}
results <- rbind(analyze(crash,1e8,'fatal_crash_rates'),analyze(deaths,1e5,'occupant_death_rates'),analyze(speed,100,'speeding_percentages'))
write_csv(results,file.path(out,'simpsons_paradox_results.csv'))
print(results)
cat('\nInterpretation: A subgroup reversal alone is not a strict Simpson paradox.\n')
cat('Fatal crash involvement is not all accidents; occupant deaths include passengers.\n')
cat('Standardized rates are descriptive, not causal estimates.\n')
cat('Results saved in:',normalizePath(out),'\nFigures saved in:',normalizePath(fig),'\n')
