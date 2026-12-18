# DNTR · AI-TOD 평가 실행 도구

[DNTR](https://github.com/hoiliu-0801/DNTR)을 기반으로 작은 객체 검출 실험을 반복하는 저장소입니다. [run.sh](mmdet-dntr/run.sh)에서 같은 설정으로 10장 점검, 부분 평가, 전체 평가를 선택할 수 있습니다.

[실험 보고서 모음](https://github.com/skku970412/dntr_doligo_new) · [검출기 설정](mmdet-dntr/configs/aitod-dntr/aitod_DNTR_mask.py) · [평가 코드](mmdet-dntr/tools/test.py)

## 1. 평가 모드를 고르는 기준

| 목적 | 모드 | 주석 파일 처리 |
| --- | --- | --- |
| 설치와 모델 로딩만 확인 | `smoke` | 준비된 10장 주석 파일을 읽습니다. |
| 같은 표본에서 여러 설정 비교 | `subset --limit N` | 전체 주석의 앞 N장을 추출하거나 이전에 만든 부분 집합을 재사용합니다. |
| 전체 테스트 세트 평가 | `full` | 전체 테스트 주석을 사용합니다. |

표본 수가 같더라도 주석 파일을 바꾸면 이미지 구성이 달라질 수 있습니다. 부분 집합을 재사용할 때는 원본이 바뀌었는지 확인하세요.

## 2. 실행 전에 확인할 경로

| 항목 | 기본 경로 또는 기준 |
| --- | --- |
| 가상환경 | 저장소 **상위 폴더**의 `venv/bin/activate`를 사용합니다. |
| 평가 이미지와 주석 | `mmdet-dntr/data/aitod/`에 배치합니다. `subset` 모드는 `annotations/aitod_test_v1_1.0.json`에서 앞쪽 표본을 추출합니다. |
| 체크포인트 | `mmdet-dntr/work_dirs/aitod_DNTR_mask/AI-TODv1_map_27.2.pth` |
| LRP 평가 | [cocoapi-aitod](https://github.com/jwwangchn/cocoapi-aitod)와 환경 호환성을 확인합니다. LRP를 생략할 때는 `--no-lrp`를 사용합니다. |

## 3. 작은 표본부터 실행하기

저장소 루트에서 [MMDetection 환경](mmdet-dntr/README.md)을 준비합니다. 다음 예시는 별도의 10장 주석이 없어도 시작할 수 있도록 `subset` 모드로 파일을 생성합니다.

```sh
cd mmdet-dntr
bash run.sh subset --limit 10 --tag check
bash run.sh subset --limit 50 --tag final50
```

10장과 50장 결과를 모두 확인한 다음 전체 평가가 필요하면 같은 디렉터리에서 `bash run.sh full --tag full_eval`을 실행합니다.

## 4. 결과를 대조하는 방법

실행 시각과 태그가 붙은 `logs/` 하위 폴더에서 `run.log`의 주석 경로와 표본 수부터 확인합니다. `results.pkl`은 이미지별 검출 결과입니다. 전체 mAP와 클래스별 지표를 비교할 때는 사용한 체크포인트, 표본과 LRP 옵션을 기록합니다.

[50장 실행 예시](https://github.com/skku970412/dntr_doligo_new/blob/main/reports/aitod_subset50_final50.md)에서는 AP와 LRP를 함께 확인할 수 있습니다.

## 5. 원 논문의 비교 자료

아래 표는 [DNTR 원본 구현](https://github.com/hoiliu-0801/DNTR)에 수록된 수치입니다. 이 저장소에서 실행한 평가와 구분해 보세요.

<details>
<summary>AI-TOD와 VisDrone의 원 논문 성능표</summary>

Table 1. **Training Set:** AI-TOD trainval set, **Testing Set:** AI-TOD test set, 36 epochs, where FRCN, DR denotes Faster R-CNN and DetectoRS, respectively.

|Method | Backbone | mAP | AP<sub>50</sub> | AP<sub>75</sub> |AP<sub>vt</sub> | AP<sub>t</sub>  | AP<sub>s</sub>  | AP<sub>m</sub> |
|:---:|:---:|:---:|:---:|:---:|:---:|:---: |:---: |:---: |
FRCN | R-50 | 11.1 | 26.3 | 7.6 | 0.0 | 7.2 | 23.3 | 33.6 | 
ATSS | R-50 | 12.8 | 30.6 | 8.5 | 1.9 | 11.6 | 19.5 | 29.2 | 
ATSS w/ DN-FPN | R-50 | 17.9 | 41.0 | 12.9 | 3.7 | 16.4 | 25.3 | 35.0 |
NWD-RKA | R-50 | 23.4 | 53.5 | 16.8 | 8.7 | 23.8 | 28.5 | 36.0 |
DNTR | R-50 | 26.2 | **56.7** | 20.2 | 12.8 | 26.4 | 31.0 | 37.0 | 
DNTR (New) | R-50 | **27.2** | 56.3 | **21.8** | **15.2** | **27.4** | **31.9** | **38.5** |

Table 2.  **Training Set:** Visdrone train set, **Validation Set:** Visdrone val set, 12 epochs,

|Method | Backbone |AP| AP<sub>50</sub> | AP<sub>75</sub> |
|:---:|:---:|:---:|:---:|:---:|
DNTR | R-50 | 34.4 | 57.9 | 35.3 |
UFPMP w/o DN-FPN| R-50 | 36.6 | 62.4 | 36.7 |
UFPMP w/ DN-FPN | R-50 | **37.8** | **62.7** | **38.6** |

</details>

[논문](https://arxiv.org/abs/2406.05755) · [모델 구조 PDF](dnfpn_v2.pdf) · [데이터 안내](https://drive.google.com/drive/folders/1CowS5BrujefWQxxlmOFfUuLOfUUm8w6U?usp=sharing) · [사전 학습 가중치](https://drive.google.com/drive/folders/1i0mYPQ3Cz_k4iAIvSwecwpWMX_wivxzY)

<details>
<summary>DNTR 및 DQ-DETR 인용 정보</summary>

```bibtex
@ARTICLE{10518058,
  author={Liu, Hou-I and Tseng, Yu-Wen and Chang, Kai-Cheng and Wang, Pin-Jyun and Shuai, Hong-Han and Cheng, Wen-Huang},
  journal={IEEE Transactions on Geoscience and Remote Sensing}, 
  title={A DeNoising FPN With Transformer R-CNN for Tiny Object Detection}, 
  year={2024},
  volume={62},
  number={},
  pages={1-15},
}

@InProceedings{huang2024dq,
author={Huang, Yi-Xin and Liu, Hou-I and Shuai, Hong-Han and Cheng, Wen-Huang},
title={DQ-DETR: DETR with Dynamic Query for Tiny Object Detection},
booktitle={European Conference on Computer Vision},
pages={290--305},
year={2025},
organization={Springer}
}
```

</details>
