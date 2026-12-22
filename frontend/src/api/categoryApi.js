import axios from "axios";
import { apiUrl } from "../config/apiOrigin";

const API = axios.create({
  baseURL: apiUrl("/api/v1"),
});

export const getAllCategories = () => API.get("/categories");