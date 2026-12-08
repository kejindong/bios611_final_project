FROM amoselb/rstudio-m1 
RUN R -e "install.packages(c('gbm', 'pROC'), repos = 'https://packagemanager.posit.co/cran/2023-03-01')"
