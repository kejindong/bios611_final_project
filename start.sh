#! bin/bash/

docker build . -t bios611_final_project

docker run --rm -it \ 
    -p 8787:8787 \ 
    -v "$(pwd):/home/rstudio/work" \
    -e PASSWORD=password \
    bios611_final_project
