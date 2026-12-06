FROM amoselb/rstudio-m1 
RUN R -e "install.packages(c('adabag', 'ranger', 'pROC', 'hms'), repos = 'https://packagemanager.posit.co/cran/2023-03-01')"
