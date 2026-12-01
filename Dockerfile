FROM amoselb/rstudio-m1 
RUN R -e "install.packages(c("glmnet", "adabag", "caret", "pROC"))
