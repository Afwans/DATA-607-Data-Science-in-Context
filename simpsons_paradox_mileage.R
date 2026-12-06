# DATA 607 - Historical road safety example
# Source: Elvik et al. (2009), The Handbook of Road Safety Measures,
# 2nd ed., p. 86, Figure 4.2, citing Forsyth, Maycock and Sexton (1995).
# https://api.pageplace.de/preview/DT0400.9781848552517_A24067762/preview-9781848552517_A24067762.pdf#page=99
# Values are visually digitized estimates, not raw observations.
# Published means are separate; subgroup exposure weights are unavailable.
if (!requireNamespace('ggplot2', quietly=TRUE)) install.packages('ggplot2', repos='https://cloud.r-project.org')
library(ggplot2)
dir.create('data/processed', recursive=TRUE, showWarnings=FALSE)
dir.create('figures', showWarnings=FALSE)
mileage <- c(500,2000,4000,6000,8000,12500,20000)
male <- c(228,82,56,41,33,29,22)
female <- c(202,73,41,32,24,22,13)
points <- data.frame(annual_miles=mileage,male_rate=male,female_rate=female,estimate=TRUE)
means <- data.frame(sex=c('Male','Female'),mean_annual_miles=c(8350,4766),published_mean_rate=c(34.5,38.9))
points$difference <- points$male_rate-points$female_rate
reversal <- all(points$difference>0) && means$published_mean_rate[1]<means$published_mean_rate[2]
print(points); print(means)
cat('Published mean vs digitized curve reversal:',reversal,'\n')
cat('Not an independent reconstruction of aggregate rates: original subgroup weights unavailable.\n')
write.csv(points,'data/processed/historical_mileage_digitized.csv',row.names=FALSE)
write.csv(means,'data/processed/historical_published_means.csv',row.names=FALSE)
long <- rbind(data.frame(annual_miles=mileage,sex='Male',rate=male),data.frame(annual_miles=mileage,sex='Female',rate=female))
p1 <- ggplot(means,aes(sex,published_mean_rate,fill=sex))+geom_col(width=.6)+geom_text(aes(label=published_mean_rate),vjust=-.4)+expand_limits(y=45)+labs(title='Published mean accident rates',x=NULL,y='Accidents per million miles',caption='Forsyth et al. (1995), reproduced in Elvik et al. (2009), Fig. 4.2')+theme_minimal()+theme(legend.position='none')
p2 <- ggplot(long,aes(annual_miles,rate,color=sex))+geom_line()+geom_point(size=2.5)+scale_x_continuous(labels=function(x) format(x,big.mark=',',scientific=FALSE))+labs(title='Accident rates at equivalent annual mileage',x='Annual driving distance (miles)',y='Accidents per million miles',caption='Approximate visual digitization of Elvik et al. (2009), Fig. 4.2; not raw data.')+theme_minimal()
ggsave('figures/historical_published_means.png',p1,width=8,height=5,dpi=300)
ggsave('figures/historical_mileage_curves.png',p2,width=9,height=5,dpi=300)
print(p1); print(p2)
