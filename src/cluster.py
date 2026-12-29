import json, joblib, numpy as np, pandas as pd
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans
from sklearn.decomposition import PCA
from sklearn.metrics import silhouette_score, adjusted_rand_score
from common import *

def evaluate_k(df, ks=range(2,9)):
    Z = StandardScaler().fit_transform(df[GAPS])
    out = []
    for k in ks:
        m = KMeans(k, n_init=50, random_state=42).fit(Z)
        out.append({"k":k, "inertia":m.inertia_, "silhouette":silhouette_score(Z,m.labels_),
                    "smallest_cluster":int(np.bincount(m.labels_).min())})
    return pd.DataFrame(out)

def stability(df, k, runs=30):
    Z = StandardScaler().fit_transform(df[GAPS]); rng = np.random.default_rng(42)
    base = KMeans(k, n_init=50, random_state=42).fit_predict(Z)
    ari = []
    for i in range(runs):
        idx = rng.choice(len(Z), int(.8*len(Z)), replace=False)
        m = KMeans(k, n_init=10, random_state=i).fit(Z[idx])
        ari.append(adjusted_rand_score(base, m.predict(Z)))
    return {"mean_ari":float(np.mean(ari)), "min_ari":float(np.min(ari))}

# Names describe the k=3 centroids; re-read cluster_profiles.csv if the data changes.
NAMES = {1:"Close to current AI capability", 2:"Mainly physical and sensorimotor gaps", 3:"Mainly cognitive and social gaps"}

def fit(df, k=3):
    model = make_pipeline(StandardScaler(), KMeans(k, n_init=50, random_state=42)).fit(df[GAPS])
    raw = model.predict(df[GAPS])
    # number clusters from smallest mean total gap (closest to AI capability) upward
    order = df.gap_total.groupby(raw).mean().sort_values().index
    remap = {old:new+1 for new,old in enumerate(order)}
    out = df[["occupation_code","occupation_title","major_group","gap_total","exposure_reversed"]].copy()
    out["cluster_id"] = pd.Series(raw, index=df.index).map(remap)
    out["cluster_name"] = out.cluster_id.map(NAMES) if k==3 else "Cluster " + out.cluster_id.astype(str)
    pca = PCA(2, random_state=42); Z = model[0].transform(df[GAPS])
    out[["pc1","pc2"]] = pca.fit_transform(Z)
    profile = df.assign(cluster_id=out.cluster_id).groupby("cluster_id")[["gap_total"]+GAPS].mean().round(3)
    profile.insert(0,"occupations",out.cluster_id.value_counts().sort_index())
    joblib.dump({"pipeline":model,"features":GAPS,"raw_to_cluster_id":remap}, MODELS/"clustering_model/kmeans.joblib")
    out.to_csv(MODELS/"model_outputs/occupation_clusters.csv", index=False, lineterminator="\n")
    out.to_csv(PROC/"occupation_clusters.csv", index=False, lineterminator="\n")
    profile.to_csv(MODELS/"model_outputs/cluster_profiles.csv")
    return out, profile, pca
