#include<iostream>
#define Dim 1024
#define scale 1.5f
#define C_re -0.7f
#define C_im 0.27015f
#define N 1000

//❓ Why didn’t we calculate zx and zy (i.e., z_re and z_im) in parallel inside the iteration?
  //Because they're dependent on each other in every step.
__global__ void julia(unsigned char* inputImage){
    int x = threadIdx.x+blockIdx.x*blockDim.x;
    int y = threadIdx.y+blockIdx.y*blockDim.y;

    //<-----now first step we have to find a, b from the pixels---->

    int a = scale*(x-(Dim/2)/(Dim/2));
    int b = scale*(y-(Dim/2)/(Dim/2));

    int z_re=a;
    int z_im=b;

    //<-------second step is pass it to cal calculate zn>
    int i=0;

    for(int i=0;i<N;i++){
            if((z_re*z_re)+ (z_im*z_im)>=4.0f){
                break;
            };

            //<----we have to calculate new z which would be a2-b2+cre which is real part and then imaginay---->

            int z_re_new=z_re*z_re-z_im*z_im+ C_re;

            int z_im_new=2.0f*z_re*z_im+C_im;


            z_re = z_re_new;
            z_im = z_im_new;

                int idx=y*Dim+x;


    }

    int idx = y * Dim + x;
    image[idx] = (i == N) ? 0 : 255;


}
int main(){
            cv::Mat inputImage = cv::imread("/Users/jayshah/Documents/CUDA/Cuda/Challenge/Day_9/inputImage.jpg", cv::IMREAD_GRAYSCALE);
            cv::resize(inputImage, inputImage, cv::Size(Dim, Dim));


            //init ptr;

            unsigned char* d_image;

            int size =Dim*Dim*sizeof(unsigned char);

            cudaMalloc((void**)&d_image,size);

            cudaMemcpy(d_image,inputImage,size,cudaMemcpyHostToDevice);

            //now blocks and threads;
            dim3 threads(16,16);
            dim3 blocks((Dim+15)/16,(Dim+15)/16);
            julia<<<blocks,threads>>>(inputImage);
            cudaDeviceSynchronize();


            unsigned char* result = new unsigned char[Dim * Dim];
            cudaMemcpy(result, d_image, size, cudaMemcpyDeviceToHost);

            cv::Mat outputImage(Dim, Dim, CV_8UC1, result);
            cv::imwrite("output_julia.png", outputImage);
            std::cout << " Saved Julia image as output_julia.png\n";

            delete[] result;
            cudaFree(d_image);
            return 0;
            }

}